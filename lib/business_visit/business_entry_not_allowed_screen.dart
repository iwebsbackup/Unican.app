import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'business_options.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_final_screen.dart';
import 'business_remarks.dart';
import 'business_steps.dart';

/// Company Exist = Yes, Entry Allowed = No -> details form.
class BusinessEntryNotAllowedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessEntryNotAllowedScreen({
    super.key,
    required this.verificationCase,
  });

  @override
  State<BusinessEntryNotAllowedScreen> createState() =>
      _BusinessEntryNotAllowedScreenState();
}

class _BusinessEntryNotAllowedScreenState
    extends State<BusinessEntryNotAllowedScreen> {
  String? _callingResponse;
  String? _confirmation;
  String? _totalFloor;
  String? _premisesFloor;
  String? _locality;
  final _metCtrl = TextEditingController();
  final _nameBoardCtrl = TextEditingController();
  final _landAreaCtrl = TextEditingController();
  final _commentsCtrl = TextEditingController();

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      _metCtrl.text.trim().isNotEmpty &&
      _nameBoardCtrl.text.trim().isNotEmpty &&
      _landAreaCtrl.text.trim().isNotEmpty &&
      _commentsCtrl.text.trim().isNotEmpty &&
      isFilled(_callingResponse) &&
      isFilled(_confirmation) &&
      isFilled(_totalFloor) &&
      isFilled(_premisesFloor) &&
      isFilled(_locality);

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _callingResponse = _opt(c.callingResponse);
    _confirmation = _opt(c.bvCompanyConfirmation);
    _totalFloor = _opt(c.bvTotalFloor);
    _premisesFloor = _opt(c.bvPremisesFloor);
    _locality = _opt(c.bvLocality);
    _metCtrl.text = c.bvMetNeighbours;
    _nameBoardCtrl.text = c.bvCurrentCompany;
    _landAreaCtrl.text = c.bvLandArea;
    _commentsCtrl.text = c.bvComments;

    _auto.watch(_metCtrl);
    _auto.watch(_nameBoardCtrl);
    _auto.watch(_landAreaCtrl);
    _auto.watch(_commentsCtrl);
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
    c.visitType = 'business';
    c.traced = true;
    c.bvCompanyExists = true;
    c.bvEntryAllowed = false;
    c.callingResponse = _callingResponse ?? '';
    c.bvMetNeighbours = _metCtrl.text.trim();
    c.bvCompanyConfirmation = _confirmation ?? '';
    c.bvCurrentCompany = _nameBoardCtrl.text.trim();
    c.bvTotalFloor = _totalFloor ?? '';
    c.bvPremisesFloor = _premisesFloor ?? '';
    c.bvLandArea = _landAreaCtrl.text.trim();
    c.bvLocality = _locality ?? '';
    c.bvComments = _commentsCtrl.text.trim();
    c.generatedRemarks = buildBusinessEntryNotAllowedRemarks(c);
    c.finalStatus = 'Traced — Entry Not Allowed';

    VerificationStore.instance.saveDraft(c, businessEntryNotAllowedStep);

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
    _metCtrl.dispose();
    _nameBoardCtrl.dispose();
    _landAreaCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return BusinessScaffold(
      title: 'Entry Not Allowed',
      subtitle: 'Company exist',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessSection(
            title: 'Contact & Neighbours',
            icon: Icons.people_alt_rounded,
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
              BusinessTextField(
                label: 'Met Neighbour (Name & Designation)',
                icon: Icons.badge_rounded,
                controller: _metCtrl,
              ),
            ],
          ),
          BusinessSection(
            title: 'Company Details',
            icon: Icons.business_rounded,
            children: [
              BusinessDropdown(
                label: 'Confirmation about Company',
                icon: Icons.fact_check_rounded,
                options: const [
                  'Previously company existed but now shifted',
                  'Given company does not exist here',
                  'Recently shifted',
                  'Any other',
                ],
                value: _confirmation,
                onChanged: (v) {
                  setState(() => _confirmation = v);
                  _auto.poke();
                },
              ),
              BusinessTextField(
                label: 'Current Company (Name Board Seen)',
                icon: Icons.storefront_rounded,
                controller: _nameBoardCtrl,
              ),
            ],
          ),
          BusinessSection(
            title: 'Building Details',
            icon: Icons.apartment_rounded,
            children: [
              BusinessDropdown(
                label: 'Total Floor',
                icon: Icons.layers_rounded,
                options: BusinessOptions.totalFloor,
                value: _totalFloor,
                onChanged: (v) {
                  setState(() => _totalFloor = v);
                  _auto.poke();
                },
              ),
              BusinessDropdown(
                label: 'Premises Exist on which Floor',
                icon: Icons.stairs_rounded,
                options: BusinessOptions.officeFloor,
                value: _premisesFloor,
                onChanged: (v) {
                  setState(() => _premisesFloor = v);
                  _auto.poke();
                },
              ),
              BusinessTextField(
                label: 'Land Area',
                icon: Icons.square_foot_rounded,
                controller: _landAreaCtrl,
              ),
              BusinessDropdown(
                label: 'Locality of Address',
                icon: Icons.location_city_rounded,
                options: BusinessOptions.locality,
                value: _locality,
                onChanged: (v) {
                  setState(() => _locality = v);
                  _auto.poke();
                },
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
