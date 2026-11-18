import 'package:flutter/material.dart';
import '../models/assigned_address.dart';
import '../models/verification_case.dart';
import '../services/verification_store.dart';
import '../business_visit/business_ui.dart';
import '../widgets/auto_advance.dart';
import 'verification_media_screen.dart';
import 'verification_neighbor_screen.dart';
import 'verification_not_confirmed_screen.dart';
import 'verification_confirmed_screen.dart';
import 'verification_residing_screen.dart';
import 'verification_untraced_screen.dart';

class VerificationAddressScreen extends StatefulWidget {
  final AssignedAddress assignedAddress;

  const VerificationAddressScreen({
    super.key,
    required this.assignedAddress,
  });

  @override
  State<VerificationAddressScreen> createState() =>
      _VerificationAddressScreenState();
}

class _VerificationAddressScreenState
    extends State<VerificationAddressScreen> {
  late final VerificationCase _case;
  String? _tracedChoice;
  int _resumeStep = 1;

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: () => _tracedChoice != null,
    onReady: _next,
  );

  @override
  void dispose() {
    _auto.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final assigned = widget.assignedAddress;

    final draft = VerificationStore.instance.getDraft(assigned.id);
    final draftCase = draft?['case'];
    if (draft != null && draftCase is Map) {
      final map = Map<String, dynamic>.from(draftCase);
      _case = VerificationCase.fromMap(
        (map['id'] ?? assigned.caseId).toString(),
        map,
      );
      _tracedChoice = _case.traced == null
          ? null
          : (_case.traced! ? 'Yes' : 'No');
      _resumeStep = (draft['step'] as num?)?.toInt() ?? 1;
    } else {
      _case = VerificationCase(
        address: assigned.fullAddress,
        applicantName: assigned.applicantName,
        caseId: assigned.caseId,
        clientName: assigned.clientName,
        phone: assigned.phone,
        firebaseKey: assigned.id,
      );
      _resumeStep = 1;
    }

    if (assigned.isClosed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This case is closed')),
        );
        Navigator.pop(context);
      });
      return;
    }

    if (_resumeStep > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _resume());
    }
  }

  void _resume() {
    if (!mounted) return;
    final c = _case;
    final media = VerificationMediaScreen(verificationCase: c);
    final neighbor = VerificationNeighborScreen(verificationCase: c);
    final residing = VerificationResidingScreen(verificationCase: c);
    // Rebuild the screens in the order they were opened, so Back goes to the
    // screen opened just before.
    final List<Widget> chain = switch (_resumeStep) {
      2 => [media],
      3 => [media, neighbor],
      4 => [
          media,
          neighbor,
          if (c.neighborConfirmed != true) residing,
          VerificationConfirmedScreen(verificationCase: c),
        ],
      5 => [media, neighbor, residing],
      6 => [
          media,
          neighbor,
          residing,
          VerificationNotConfirmedScreen(verificationCase: c),
        ],
      7 => [media, VerificationUntracedScreen(verificationCase: c)],
      _ => const <Widget>[],
    };
    if (chain.isEmpty) return;
    pushRouteChain(context, chain);
  }

  void _next() {
    if (_tracedChoice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select Yes or No first')),
      );
      return;
    }

    _case.traced = _tracedChoice == 'Yes';
    VerificationStore.instance.saveDraft(_case, 2);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerificationMediaScreen(verificationCase: _case),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assigned = widget.assignedAddress;

    return BusinessScaffold(
      title: 'Residence Verification',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessInfoCard(
            icon: Icons.person_outline_rounded,
            title: assigned.applicantName.isEmpty
                ? assigned.caseId
                : assigned.applicantName,
            lines: [
              if (assigned.caseId.isNotEmpty &&
                  assigned.applicantName.isNotEmpty)
                (Icons.tag_rounded, 'Case ID: ${assigned.caseId}'),
              if (assigned.clientName.isNotEmpty)
                (Icons.business_center_rounded, assigned.clientName),
              if (assigned.phone.isNotEmpty)
                (Icons.call_rounded, assigned.phone),
              if (_case.address.isNotEmpty)
                (Icons.location_on_rounded, _case.address),
            ],
          ),
          BusinessSection(
            title: 'Address Traced?',
            icon: Icons.pin_drop_rounded,
            children: [
              BusinessChoiceGroup(
                choices: BusinessChoiceGroup.yesNo,
                value: _tracedChoice,
                onChanged: (v) {
                  setState(() => _tracedChoice = v);
                  _auto.poke();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
