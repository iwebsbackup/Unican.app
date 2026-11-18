import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import '../services/verification_store.dart';
import 'business_entry_allowed_screen.dart';
import 'business_steps.dart';
import 'business_company_not_exist_screen.dart';

/// Traced = Yes -> "Company Exist?" Yes / No.
/// Yes -> coming soon. No -> company-not-exist questions.
class BusinessCompanyExistScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessCompanyExistScreen({super.key, required this.verificationCase});

  @override
  State<BusinessCompanyExistScreen> createState() =>
      _BusinessCompanyExistScreenState();
}

class _BusinessCompanyExistScreenState
    extends State<BusinessCompanyExistScreen> {
  String? _choice; // 'Yes' | 'No'

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: () => _choice != null,
    onReady: _next,
  );

  @override
  void initState() {
    super.initState();
    final v = widget.verificationCase.bvCompanyExists;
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
    c.bvCompanyExists = _choice == 'Yes';

    final Widget screen;
    if (c.bvCompanyExists!) {
      VerificationStore.instance.saveDraft(c, businessEntryStep);
      screen = BusinessEntryAllowedScreen(verificationCase: c);
    } else {
      screen = BusinessCompanyNotExistScreen(verificationCase: c);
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
        title: 'Company Exist?',
        icon: Icons.apartment_rounded,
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
