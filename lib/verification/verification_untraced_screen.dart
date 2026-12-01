import 'package:flutter/material.dart';
import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'verification_widgets.dart';
import '../widgets/auto_advance.dart';
import '../widgets/gradient_button.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import 'verification_final_screen.dart';

class VerificationUntracedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const VerificationUntracedScreen({super.key, required this.verificationCase});

  @override
  State<VerificationUntracedScreen> createState() =>
      _VerificationUntracedScreenState();
}

class _VerificationUntracedScreenState
    extends State<VerificationUntracedScreen> {
  String? _reason;
  String? _requireToTrace;
  String? _callingResponse;
  final _lastLocationCtrl = TextEditingController();
  final _commentsCtrl = TextEditingController();

  bool _fetchingLocation = false;

  bool _isComplete() =>
      isFilled(_reason) &&
      isFilled(_requireToTrace) &&
      isFilled(_callingResponse) &&
      _lastLocationCtrl.text.trim().isNotEmpty &&
      _commentsCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _reason = _opt(c.reasonOfUntraced);
    _requireToTrace = _opt(c.requireToTrace);
    _callingResponse = _opt(c.callingResponse);
    _lastLocationCtrl.text = c.lastLocation;
    _commentsCtrl.text = c.untracedComments;

    if (_lastLocationCtrl.text.trim().isEmpty) _fetchLocation();
  }

  /// Fills Last Location from GPS (address if reachable, else coordinates).
  Future<void> _fetchLocation({bool force = false}) async {
    if (_fetchingLocation) return;
    setState(() => _fetchingLocation = true);
    String? text;
    try {
      final pos = await LocationService().getCurrentPosition();
      if (pos != null) {
        final addr = await GeocodingService.instance
            .reverseGeocode(pos.latitude, pos.longitude);
        text = addr?.full ??
            '${pos.latitude.toStringAsFixed(6)}, '
                '${pos.longitude.toStringAsFixed(6)}';
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _fetchingLocation = false);
    // Never overwrite what the user already typed (unless refresh tapped).
    if (text != null && (force || _lastLocationCtrl.text.trim().isEmpty)) {
      _lastLocationCtrl.text = text;
    } else if (text == null && force) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not get location')),
      );
    }
  }

  String? _opt(String value) => value.isEmpty ? null : value;

  void _next() {
    if (!_isComplete()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill all fields')),
      );
      return;
    }
    final c = widget.verificationCase;
    c.reasonOfUntraced = _reason ?? '';
    c.requireToTrace = _requireToTrace ?? '';
    c.callingResponse = _callingResponse ?? '';
    c.lastLocation = _lastLocationCtrl.text;
    c.untracedComments = _commentsCtrl.text;
    c.generatedRemarks = c.buildUntracedRemarks();
    c.finalStatus = 'Untraced';

    VerificationStore.instance.saveDraft(c, 7);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VerificationFinalScreen(verificationCase: c)),
    );
  }

  @override
  void dispose() {
    _lastLocationCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VStepScaffold(
      title: 'Untraced Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VOtherDropdown(
            label: 'Reason of Untraced',
            options: const [
              'Address is incomplete',
              'Address exists in slum location',
              'Address is not in sequence',
              'Any other',
            ],
            value: _reason,
            onChanged: (v) => setState(() => _reason = v),
          ),
          VOtherDropdown(
            label: 'Require to Trace',
            options: const [
              'Required street number',
              'Required landmark',
              'Any other',
            ],
            value: _requireToTrace,
            onChanged: (v) => setState(() => _requireToTrace = v),
          ),
          VOtherDropdown(
            label: 'Calling Response',
            options: const [
              'Did not pick the call',
              'Number was not reachable',
              'Number was switched off',
              'Any other',
            ],
            value: _callingResponse,
            onChanged: (v) => setState(() => _callingResponse = v),
          ),
          VLabeledField(
            label: 'Last Location',
            controller: _lastLocationCtrl,
            maxLines: 2,
            helperText: _fetchingLocation ? 'Fetching current location...' : null,
            suffixIcon: _fetchingLocation
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Refresh location',
                    icon: const Icon(Icons.my_location_rounded),
                    onPressed: () => _fetchLocation(force: true),
                  ),
          ),
          VLabeledField(
            label: 'Other Observation / Verifier Comments',
            controller: _commentsCtrl,
            maxLines: 3,
          ),
          const SizedBox(height: 4),
          GradientButton(
            label: 'Next',
            icon: Icons.arrow_forward_rounded,
            onPressed: _next,
          ),
        ],
      ),
    );
  }
}