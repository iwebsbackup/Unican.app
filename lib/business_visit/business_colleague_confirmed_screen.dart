import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'business_ui.dart';
import '../widgets/auto_advance.dart';
import 'business_options.dart';
import 'business_photos_screen.dart';
import 'business_remarks.dart';
import 'business_steps.dart';

/// Entry allowed + colleague details "Confirmed" -> office profile form.
class BusinessColleagueConfirmedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const BusinessColleagueConfirmedScreen({
    super.key,
    required this.verificationCase,
  });

  @override
  State<BusinessColleagueConfirmedScreen> createState() =>
      _BusinessColleagueConfirmedScreenState();
}

class _BusinessColleagueConfirmedScreenState
    extends State<BusinessColleagueConfirmedScreen> {
  final _metPersonCtrl = TextEditingController();
  final _metDesigCtrl = TextEditingController();
  final _applicantDesigCtrl = TextEditingController();
  final _landCtrl = TextEditingController();
  final _totalEmpCtrl = TextEditingController();
  String? _seenEmp;
  final _natureCtrl = TextEditingController();
  final _commentsCtrl = TextEditingController();
  String _tenure = '';
  String? _totalFloor;
  String? _officeFloor;
  String? _locality;
  String? _idCard;
  String? _setup;
  String? _nameBoard;

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      _metPersonCtrl.text.trim().isNotEmpty &&
      _metDesigCtrl.text.trim().isNotEmpty &&
      _applicantDesigCtrl.text.trim().isNotEmpty &&
      _tenure.trim().isNotEmpty &&
      _landCtrl.text.trim().isNotEmpty &&
      _totalEmpCtrl.text.trim().isNotEmpty &&
      isFilled(_seenEmp) &&
      _natureCtrl.text.trim().isNotEmpty &&
      _commentsCtrl.text.trim().isNotEmpty &&
      isFilled(_totalFloor) &&
      isFilled(_officeFloor) &&
      isFilled(_locality) &&
      isFilled(_idCard) &&
      isFilled(_setup) &&
      isFilled(_nameBoard);

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _metPersonCtrl.text = c.bvMetPerson;
    _metDesigCtrl.text = c.bvMetDesignation;
    _applicantDesigCtrl.text = c.bvApplicantDesignation;
    _landCtrl.text = c.bvLandArea;
    _totalEmpCtrl.text = c.bvTotalEmployee;
    _seenEmp = _opt(c.bvSeenEmployee);
    _natureCtrl.text = c.bvNatureOfBusiness;
    _commentsCtrl.text = c.bvComments;
    _tenure = c.bvTenure;
    _totalFloor = _opt(c.bvTotalFloor);
    _officeFloor = _opt(c.bvPremisesFloor);
    _locality = _opt(c.bvLocality);
    _idCard = _opt(c.bvIdCard);
    _setup = _opt(c.bvSetupActivity);
    _nameBoard = _opt(c.bvNameBoardSeen);

    _auto.watch(_metPersonCtrl);
    _auto.watch(_metDesigCtrl);
    _auto.watch(_applicantDesigCtrl);
    _auto.watch(_landCtrl);
    _auto.watch(_totalEmpCtrl);
    _auto.watch(_natureCtrl);
    _auto.watch(_commentsCtrl);
  }

  String? _opt(String v) => v.isEmpty ? null : v;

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
    c.bvMetPerson = _metPersonCtrl.text.trim();
    c.bvMetDesignation = _metDesigCtrl.text.trim();
    c.bvApplicantDesignation = _applicantDesigCtrl.text.trim();
    c.bvTenure = _tenure.trim();
    c.bvTotalFloor = _totalFloor ?? '';
    c.bvPremisesFloor = _officeFloor ?? '';
    c.bvLandArea = _landCtrl.text.trim();
    c.bvLocality = _locality ?? '';
    c.bvIdCard = _idCard ?? '';
    c.bvTotalEmployee = _totalEmpCtrl.text.trim();
    c.bvSeenEmployee = _seenEmp ?? '';
    c.bvNatureOfBusiness = _natureCtrl.text.trim();
    c.bvSetupActivity = _setup ?? '';
    c.bvNameBoardSeen = _nameBoard ?? '';
    c.bvComments = _commentsCtrl.text.trim();
    c.generatedRemarks = buildBusinessColleagueConfirmedRemarks(c);
    c.finalStatus = 'Traced — Entry Allowed — Colleague Confirmed';

    VerificationStore.instance.saveDraft(c, businessConfirmedPhotosStep);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusinessPhotosScreen(
          verificationCase: c,
          draftStep: businessConfirmedPhotosStep,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _auto.dispose();
    _metPersonCtrl.dispose();
    _metDesigCtrl.dispose();
    _applicantDesigCtrl.dispose();
    _landCtrl.dispose();
    _totalEmpCtrl.dispose();
    _natureCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return BusinessScaffold(
      title: 'Office Profile',
      subtitle: 'Colleague confirmed',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessSection(
            title: 'Person Met',
            icon: Icons.badge_rounded,
            children: [
              BusinessTextField(
                label: 'Met Person Name',
                icon: Icons.person_rounded,
                controller: _metPersonCtrl,
              ),
              BusinessTextField(
                label: 'Designation',
                icon: Icons.work_outline_rounded,
                controller: _metDesigCtrl,
              ),
            ],
          ),
          BusinessSection(
            title: 'Applicant Details',
            icon: Icons.assignment_ind_rounded,
            children: [
              BusinessTextField(
                label: 'Applicant Designation',
                icon: Icons.work_rounded,
                controller: _applicantDesigCtrl,
              ),
              BusinessTenureField(
                value: _tenure,
                onChanged: (v) {
                  _tenure = v;
                  _auto.poke();
                },
              ),
              BusinessDropdown(
                label: 'ID Card Shown by Applicant',
                icon: Icons.credit_card_rounded,
                options: BusinessOptions.idCard,
                value: _idCard,
                onChanged: (v) {
                  setState(() => _idCard = v);
                  _auto.poke();
                },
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
                label: 'Office Exist on which Floor',
                icon: Icons.stairs_rounded,
                options: BusinessOptions.officeFloor,
                value: _officeFloor,
                onChanged: (v) {
                  setState(() => _officeFloor = v);
                  _auto.poke();
                },
              ),
              BusinessTextField(
                label: 'Land Area',
                icon: Icons.square_foot_rounded,
                controller: _landCtrl,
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
            title: 'Business Details',
            icon: Icons.storefront_rounded,
            children: [
              BusinessTextField(
                label: 'Nature of Business',
                icon: Icons.category_rounded,
                controller: _natureCtrl,
              ),
              BusinessTextField(
                label: 'Total Employee',
                icon: Icons.groups_rounded,
                controller: _totalEmpCtrl,
              ),
              BusinessDropdown(
                label: 'Number of Employees Seen',
                icon: Icons.visibility_rounded,
                options: BusinessOptions.employeesSeen,
                value: _seenEmp,
                onChanged: (v) {
                  setState(() => _seenEmp = v);
                  _auto.poke();
                },
              ),
              BusinessDropdown(
                label: 'Setup and Activity',
                icon: Icons.tune_rounded,
                options: BusinessOptions.setupActivity,
                value: _setup,
                onChanged: (v) {
                  setState(() => _setup = v);
                  _auto.poke();
                },
              ),
              BusinessDropdown(
                label: 'Name Board Seen',
                icon: Icons.sell_rounded,
                options: BusinessOptions.nameBoard,
                value: _nameBoard,
                onChanged: (v) {
                  setState(() => _nameBoard = v);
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