import 'package:flutter/material.dart';
import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'verification_widgets.dart';
import '../widgets/auto_advance.dart';
import 'verification_confirmed_screen.dart';
import 'verification_residing_screen.dart';

class VerificationNeighborScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const VerificationNeighborScreen({super.key, required this.verificationCase});

  @override
  State<VerificationNeighborScreen> createState() =>
      _VerificationNeighborScreenState();
}

class _VerificationNeighborScreenState
    extends State<VerificationNeighborScreen> {
  final _n1Ctrl = TextEditingController();
  final _n2Ctrl = TextEditingController();
  final _a1Ctrl = TextEditingController();
  final _a2Ctrl = TextEditingController();
  String? _confirmedChoice;

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      _n1Ctrl.text.trim().isNotEmpty &&
      _a1Ctrl.text.trim().isNotEmpty &&
      _n2Ctrl.text.trim().isNotEmpty &&
      _a2Ctrl.text.trim().isNotEmpty &&
      _confirmedChoice != null;

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _n1Ctrl.text = c.neighbor1;
    _n2Ctrl.text = c.neighbor2;
    _a1Ctrl.text = c.neighbor1Address;
    _a2Ctrl.text = c.neighbor2Address;
    _confirmedChoice = c.neighborConfirmed == null
        ? null
        : (c.neighborConfirmed! ? 'Confirmed' : 'Not confirmed');

    _auto.watch(_n1Ctrl);
    _auto.watch(_a1Ctrl);
    _auto.watch(_n2Ctrl);
    _auto.watch(_a2Ctrl);
  }

  void _next() {
    if (!_isComplete()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill all fields')),
      );
      return;
    }

    final c = widget.verificationCase;
    c.neighbor1 = _n1Ctrl.text.trim();
    c.neighbor1Address = _a1Ctrl.text.trim();
    c.neighbor2 = _n2Ctrl.text.trim();
    c.neighbor2Address = _a2Ctrl.text.trim();
    c.neighborConfirmed = _confirmedChoice == 'Confirmed';

    VerificationStore.instance.saveDraft(c, c.neighborConfirmed! ? 4 : 5);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => c.neighborConfirmed!
            ? VerificationConfirmedScreen(verificationCase: c)
            : VerificationResidingScreen(verificationCase: c),
      ),
    );
  }

  @override
  void dispose() {
    _auto.dispose();
    _n1Ctrl.dispose();
    _n2Ctrl.dispose();
    _a1Ctrl.dispose();
    _a2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VStepScaffold(
      title: 'Neighbour Check',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VLabeledField(label: '1st Neighbour Name', controller: _n1Ctrl),
          VLabeledField(
            label: '1st Neighbour Address',
            controller: _a1Ctrl,
            maxLines: 2,
          ),
          VLabeledField(label: '2nd Neighbour Name', controller: _n2Ctrl),
          VLabeledField(
            label: '2nd Neighbour Address',
            controller: _a2Ctrl,
            maxLines: 2,
          ),
          VOptionGroup(
            label: 'Details shared by neighbours about applicant',
            options: const ['Confirmed', 'Not confirmed'],
            value: _confirmedChoice,
            onChanged: (v) {
              setState(() => _confirmedChoice = v);
              _auto.poke();
            },
          ),
        ],
      ),
    );
  }
}