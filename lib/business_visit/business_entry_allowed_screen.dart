import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_colleague_screen.dart';
import 'business_entry_not_allowed_screen.dart';
import 'business_steps.dart';

/// Company Exist = Yes -> "Entry Allowed?" Yes / No.
class BusinessEntryAllowedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessEntryAllowedScreen({super.key, required this.verificationCase});

  @override
  State<BusinessEntryAllowedScreen> createState() =>
      _BusinessEntryAllowedScreenState();
}

class _BusinessEntryAllowedScreenState
    extends State<BusinessEntryAllowedScreen> {
  String? _choice; // 'Yes' | 'No'

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: () => _choice != null,
    onReady: _next,
  );

  @override
  void initState() {
    super.initState();
    final v = widget.verificationCase.bvEntryAllowed;
    _choice = v == null ? null : (v ? 'Yes' : 'No');
  }

  void _next() {
    if (_choice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select Yes or No first')),
      );
      return;
    }
    final c = widget.verificationCase;
    c.bvEntryAllowed = _choice == 'Yes';

    final Widget screen;
    if (c.bvEntryAllowed!) {
      VerificationStore.instance.saveDraft(c, businessColleagueStep);
      screen = BusinessColleagueScreen(verificationCase: c);
    } else {
      screen = BusinessEntryNotAllowedScreen(verificationCase: c);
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
    return BusinessScaffold(
      title: 'Business Verification',
      child: BusinessSection(
        title: 'Entry Allowed?',
        icon: Icons.door_front_door_rounded,
        children: [
          BusinessChoiceGroup(
            choices: BusinessChoiceGroup.yesNo,
            value: _choice,
            onChanged: (v) {
                  setState(() => _choice = v);
                  _auto.poke();
                },
          ),
        ],
      ),
    );
  }
}
