import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_coming_soon_screen.dart';
import 'business_colleague_confirmed_screen.dart';
import 'business_colleague_not_confirmed_screen.dart';
import 'business_steps.dart';

/// Entry Allowed = Yes -> colleagues + details shared about applicant.
/// More steps will follow after this screen.
class BusinessColleagueScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessColleagueScreen({super.key, required this.verificationCase});

  @override
  State<BusinessColleagueScreen> createState() =>
      _BusinessColleagueScreenState();
}

class _BusinessColleagueScreenState extends State<BusinessColleagueScreen> {
  final _colleague1Ctrl = TextEditingController();
  final _colleague2Ctrl = TextEditingController();
  String? _details;

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      _colleague1Ctrl.text.trim().isNotEmpty &&
      _colleague2Ctrl.text.trim().isNotEmpty &&
      isFilled(_details);

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _colleague1Ctrl.text = c.bvColleague1;
    _colleague2Ctrl.text = c.bvColleague2;
    _details = c.bvColleagueDetails.isEmpty ? null : c.bvColleagueDetails;

    _auto.watch(_colleague1Ctrl);
    _auto.watch(_colleague2Ctrl);
  }

  void _next() {
    if (!_isComplete()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill all fields')),
      );
      return;
    }
    final c = widget.verificationCase;
    c.visitType = 'business';
    c.traced = true;
    c.bvCompanyExists = true;
    c.bvEntryAllowed = true;
    c.bvColleague1 = _colleague1Ctrl.text.trim();
    c.bvColleague2 = _colleague2Ctrl.text.trim();
    c.bvColleagueDetails = _details ?? '';

    VerificationStore.instance.saveDraft(c, businessColleagueStep);

    // Confirmed / Not confirmed have their own flows.
    // "Any other" has no flow defined yet.
    final Widget screen = switch (c.bvColleagueDetails) {
      'Confirmed' => BusinessColleagueConfirmedScreen(verificationCase: c),
      'Not confirmed' =>
        BusinessColleagueNotConfirmedScreen(verificationCase: c),
      _ => BusinessComingSoonScreen(verificationCase: c),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  void dispose() {
    _auto.dispose();
    _colleague1Ctrl.dispose();
    _colleague2Ctrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return BusinessScaffold(
      title: 'Colleague Details',
      subtitle: 'Entry allowed',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessSection(
            title: 'Colleagues Met',
            icon: Icons.groups_rounded,
            children: [
              BusinessTextField(
                label: '1st Colleague Name & Designation',
                icon: Icons.person_rounded,
                controller: _colleague1Ctrl,
              ),
              BusinessTextField(
                label: '2nd Colleague Name & Designation',
                icon: Icons.person_outline_rounded,
                controller: _colleague2Ctrl,
              ),
            ],
          ),
          BusinessSection(
            title: 'Applicant Verification',
            icon: Icons.verified_user_rounded,
            children: [
              BusinessDropdown(
                label: 'Detail Shared by Colleague about Applicant & Working',
                icon: Icons.fact_check_rounded,
                options: const ['Confirmed', 'Not confirmed', 'Any other'],
                value: _details,
                onChanged: (v) {
                  setState(() => _details = v);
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
