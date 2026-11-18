import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/verification_store.dart';
import 'business_options.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_final_screen.dart';
import 'business_remarks.dart';
import 'business_steps.dart';

class BusinessUntracedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessUntracedScreen({super.key, required this.verificationCase});

  @override
  State<BusinessUntracedScreen> createState() => _BusinessUntracedScreenState();
}

class _BusinessUntracedScreenState extends State<BusinessUntracedScreen> {
  String? _reason;
  String? _requireToTrace;
  String? _callingResponse;
  String _lastLocation = '';
  double? _lat;
  double? _lng;
  bool _fetching = false;
  final _commentsCtrl = TextEditingController();

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      isFilled(_reason) &&
      isFilled(_requireToTrace) &&
      isFilled(_callingResponse) &&
      _lastLocation.isNotEmpty &&
      !_fetching &&
      _commentsCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _reason = _opt(c.reasonOfUntraced);
    _requireToTrace = _opt(c.requireToTrace);
    _callingResponse = _opt(c.callingResponse);
    _lastLocation = c.lastLocation;
    _lat = c.latitude;
    _lng = c.longitude;
    _commentsCtrl.text = c.untracedComments;

    _auto.watch(_commentsCtrl);
  }

  String? _opt(String value) => value.isEmpty ? null : value;

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _fetchLocation() async {
    if (_fetching) return;
    setState(() => _fetching = true);
    try {
      final pos = await LocationService().getCurrentPosition();
      if (pos == null) {
        _snack('Could not get location. Enable GPS and allow permission.');
        return;
      }
      String text =
          '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
      final geo = await GeocodingService.instance
          .reverseGeocode(pos.latitude, pos.longitude);
      if (geo != null && geo.full.trim().isNotEmpty) {
        text = '${geo.full} ($text)';
      }
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _lastLocation = text;
      });
      _auto.poke();
    } catch (_) {
      _snack('Could not get location. Try again.');
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  void _next() {
    if (_lastLocation.isEmpty) {
      _snack('Fetch your current location first');
      return;
    }
    if (!_isComplete()) {
      _snack('Fill all fields');
      return;
    }

    final c = widget.verificationCase;
    c.visitType = 'business';
    c.traced = false;
    c.reasonOfUntraced = _reason ?? '';
    c.requireToTrace = _requireToTrace ?? '';
    c.callingResponse = _callingResponse ?? '';
    c.lastLocation = _lastLocation;
    c.latitude = _lat;
    c.longitude = _lng;
    c.untracedComments = _commentsCtrl.text.trim();
    c.generatedRemarks = buildBusinessUntracedRemarks(c);
    c.finalStatus = 'Untraced';

    VerificationStore.instance.saveDraft(c, businessUntracedStep);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusinessFinalScreen(verificationCase: c),
      ),
    );
  }

  @override
  void dispose() {
    _auto.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BusinessScaffold(
      title: 'Untraced Details',
      subtitle: 'Address not traced',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessSection(
            title: 'Why Untraced',
            icon: Icons.search_off_rounded,
            children: [
              BusinessDropdown(
                label: 'Reason of Untraced',
                icon: Icons.report_problem_outlined,
                options: const [
                  'Address is incomplete',
                  'Address exists in slum location',
                  'Address is not in sequence',
                  'Any other',
                ],
                value: _reason,
                onChanged: (v) {
                  setState(() => _reason = v);
                  _auto.poke();
                },
              ),
              BusinessDropdown(
                label: 'Required to Trace',
                icon: Icons.route_rounded,
                options: const [
                  'Required street number',
                  'Required landmark',
                  'Any other',
                ],
                value: _requireToTrace,
                onChanged: (v) {
                  setState(() => _requireToTrace = v);
                  _auto.poke();
                },
              ),
            ],
          ),
          BusinessSection(
            title: 'Applicant Call',
            icon: Icons.call_rounded,
            children: [
              BusinessDropdown(
                label: 'Calling Response',
                icon: Icons.phone_callback_rounded,
                options: BusinessOptions.callingResponse,
                value: _callingResponse,
                onChanged: (v) {
                  setState(() => _callingResponse = v);
                  _auto.poke();
                },
              ),
            ],
          ),
          BusinessSection(
            title: 'Your Last Location',
            icon: Icons.my_location_rounded,
            children: [
              if (_lastLocation.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _lastLocation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _fetching ? null : _fetchLocation,
                    icon: _fetching
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _lastLocation.isEmpty
                                ? Icons.gps_fixed_rounded
                                : Icons.refresh_rounded,
                          ),
                    label: Text(
                      _lastLocation.isEmpty
                          ? 'Fetch & Save Current Location'
                          : 'Refresh Location',
                    ),
                  ),
                ),
              ),
            ],
          ),
          BusinessSection(
            title: 'Observation',
            icon: Icons.rate_review_rounded,
            children: [
              BusinessTextField(
                label: 'Other Observation / Verifier Comments',
                icon: Icons.edit_note_rounded,
                controller: _commentsCtrl,
                maxLines: 3,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
