import 'package:flutter/material.dart';

import '../models/assigned_address.dart';
import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_company_exist_screen.dart';
import 'business_company_not_exist_screen.dart';
import 'business_colleague_confirmed_screen.dart';
import 'business_colleague_not_confirmed_screen.dart';
import 'business_colleague_screen.dart';
import 'business_entry_allowed_screen.dart';
import 'business_entry_not_allowed_screen.dart';
import 'business_photos_screen.dart';
import 'business_steps.dart';
import 'business_untraced_screen.dart';

/// Entry point of the Business Visit flow (after "Start Verification").
/// All business-visit-only code lives in this folder, separate from the
/// residence flow in lib/verification.
class BusinessVisitScreen extends StatefulWidget {
  final AssignedAddress assignedAddress;

  const BusinessVisitScreen({super.key, required this.assignedAddress});

  @override
  State<BusinessVisitScreen> createState() => _BusinessVisitScreenState();
}

class _BusinessVisitScreenState extends State<BusinessVisitScreen> {
  late final VerificationCase _case;
  String? _tracedChoice; // 'Yes' | 'No'
  int _resumeStep = 1;

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: () => _tracedChoice != null,
    onReady: _next,
  );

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
    }
    _case.visitType = 'business';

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

    final chain = _resumeChain(_resumeStep);
    if (chain.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Rebuild the exact screens the user walked through, so Back goes to
        // the screen opened just before, not straight to step 1.
        pushRouteChain(context, chain);
      });
    }
  }

  /// Screens opened after step 1 to reach [step], in the order they were
  /// opened.
  List<Widget> _resumeChain(int step) {
    final c = _case;
    final company = BusinessCompanyExistScreen(verificationCase: c);
    final entry = BusinessEntryAllowedScreen(verificationCase: c);
    final colleague = BusinessColleagueScreen(verificationCase: c);
    return switch (step) {
      businessUntracedStep => [BusinessUntracedScreen(verificationCase: c)],
      businessCompanyStep => [company],
      businessCompanyNotExistStep => [
          company,
          BusinessCompanyNotExistScreen(verificationCase: c),
        ],
      businessEntryStep => [company, entry],
      businessEntryNotAllowedStep => [
          company,
          entry,
          BusinessEntryNotAllowedScreen(verificationCase: c),
        ],
      businessColleagueStep => [company, entry, colleague],
      businessConfirmedPhotosStep => [
          company,
          entry,
          colleague,
          BusinessColleagueConfirmedScreen(verificationCase: c),
          BusinessPhotosScreen(verificationCase: c, draftStep: step),
        ],
      businessNotConfirmedPhotosStep => [
          company,
          entry,
          colleague,
          BusinessColleagueNotConfirmedScreen(verificationCase: c),
          BusinessPhotosScreen(verificationCase: c, draftStep: step),
        ],
      _ => const <Widget>[],
    };
  }

  void _next() {
    if (_tracedChoice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select Yes or No first')),
      );
      return;
    }

    _case.traced = _tracedChoice == 'Yes';

    final Widget screen;
    if (_case.traced!) {
      VerificationStore.instance.saveDraft(_case, businessCompanyStep);
      screen = BusinessCompanyExistScreen(verificationCase: _case);
    } else {
      screen = BusinessUntracedScreen(verificationCase: _case);
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  void dispose() {
    _auto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assigned = widget.assignedAddress;

    return BusinessScaffold(
      title: 'Business Verification',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessInfoCard(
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
