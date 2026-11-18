import 'package:flutter/material.dart';
import '../models/verification_case.dart';
import '../services/verification_store.dart';
import 'verification_widgets.dart';
import '../widgets/auto_advance.dart';
import 'verification_final_screen.dart';

class VerificationConfirmedScreen extends StatefulWidget {
  final VerificationCase verificationCase;

  const VerificationConfirmedScreen({super.key, required this.verificationCase});

  @override
  State<VerificationConfirmedScreen> createState() =>
      _VerificationConfirmedScreenState();
}

class _VerificationConfirmedScreenState
    extends State<VerificationConfirmedScreen> {
  final _metPersonCtrl = TextEditingController();
  String? _relation;
  String? _residenceConfirmation;
  final _tenureCtrl = TextEditingController();
  String? _ownership;
  final _rentCtrl = TextEditingController();
  final _landlordCtrl = TextEditingController();
  String? _building;
  String? _totalFloors;
  String? _applicantFloor;
  final _landAreaCtrl = TextEditingController();
  String? _locality;
  String? _document;
  String? _familyMembers;
  String? _earners;
  final _commentsCtrl = TextEditingController();

  late final AutoAdvance _auto = AutoAdvance(
    this,
    isReady: _isComplete,
    onReady: _next,
  );

  bool _isComplete() =>
      _metPersonCtrl.text.trim().isNotEmpty &&
      _tenureCtrl.text.trim().isNotEmpty &&
      _landAreaCtrl.text.trim().isNotEmpty &&
      _commentsCtrl.text.trim().isNotEmpty &&
      (_ownership != 'Rented' ||
          (_rentCtrl.text.trim().isNotEmpty &&
              _landlordCtrl.text.trim().isNotEmpty)) &&
      isFilled(_relation) &&
      isFilled(_residenceConfirmation) &&
      isFilled(_ownership) &&
      isFilled(_building) &&
      isFilled(_totalFloors) &&
      isFilled(_applicantFloor) &&
      isFilled(_locality) &&
      isFilled(_document) &&
      isFilled(_familyMembers) &&
      isFilled(_earners);

  @override
  void initState() {
    super.initState();
    final c = widget.verificationCase;
    _metPersonCtrl.text = c.metPersonName;
    _relation = _opt(c.relationWithApplicant);
    _residenceConfirmation = _opt(c.residenceConfirmation);
    _tenureCtrl.text = c.tenureOfResidence;
    _ownership = _opt(c.ownershipOfResidence);
    _rentCtrl.text = c.rentAmount;
    _landlordCtrl.text = c.landlordName;
    _building = _opt(c.buildingDescription);
    _totalFloors = _opt(c.totalFloors);
    _applicantFloor = _opt(c.applicantFloor);
    _landAreaCtrl.text = c.landArea;
    _locality = _opt(c.localityOfAddress);
    _document = _opt(c.documentShown);
    _familyMembers = _opt(c.totalFamilyMembers);
    _earners = _opt(c.numberOfEarners);
    _commentsCtrl.text = c.verifierComments;

    _auto.watch(_metPersonCtrl);
    _auto.watch(_tenureCtrl);
    _auto.watch(_rentCtrl);
    _auto.watch(_landlordCtrl);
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
    c.metPersonName = _metPersonCtrl.text;
    c.relationWithApplicant = _relation ?? '';
    c.residenceConfirmation = _residenceConfirmation ?? '';
    c.tenureOfResidence = _tenureCtrl.text;
    c.ownershipOfResidence = _ownership ?? '';
    c.rentAmount = _rentCtrl.text;
    c.landlordName = _landlordCtrl.text;
    c.buildingDescription = _building ?? '';
    c.totalFloors = _totalFloors ?? '';
    c.applicantFloor = _applicantFloor ?? '';
    c.landArea = _landAreaCtrl.text;
    c.localityOfAddress = _locality ?? '';
    c.documentShown = _document ?? '';
    c.totalFamilyMembers = _familyMembers ?? '';
    c.numberOfEarners = _earners ?? '';
    c.verifierComments = _commentsCtrl.text;
    c.applicantResidingThere ??=
        !(_residenceConfirmation ?? '').toLowerCase().contains('not residing');
    c.generatedRemarks = c.buildConfirmedRemarks();
    c.finalStatus = c.applicantResidingThere!
        ? 'Traced — Confirmed — Residing'
        : 'Traced — Confirmed — Not Residing';

    VerificationStore.instance.saveDraft(c, 4);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerificationFinalScreen(verificationCase: c),
      ),
    );
  }

  @override
  void dispose() {
    _auto.dispose();
    _metPersonCtrl.dispose();
    _tenureCtrl.dispose();
    _rentCtrl.dispose();
    _landlordCtrl.dispose();
    _landAreaCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VStepScaffold(
      title: 'Residence Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VLabeledField(label: 'Met Person Name', controller: _metPersonCtrl),
          VOtherDropdown(
            label: 'Relation with the Applicant',
            options: const [
              'Self',
              'Spouse',
              'Brother',
              'Sister',
              'Father',
              'Mother',
              'Son',
              'Any other',
            ],
            value: _relation,
            onChanged: (v) {
              setState(() => _relation = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Applicant Residence Confirmation',
            options: const ['Residing here', 'Not residing here', 'Any other'],
            value: _residenceConfirmation,
            onChanged: (v) {
              setState(() => _residenceConfirmation = v);
              _auto.poke();
            },
          ),
          VLabeledField(label: 'Tenure of Residence', controller: _tenureCtrl),
          VOtherDropdown(
            label: 'Ownership of Residence',
            options: const [
              'Owned',
              'Rented',
              'Parental owned',
              'Company provided',
              'Relative owned',
              'Govt. provided',
              'Any other',
            ],
            value: _ownership,
            onChanged: (v) {
              setState(() => _ownership = v);
              _auto.poke();
            },
          ),
          if (_ownership == 'Rented') ...[
            VLabeledField(label: 'Rent Amount', controller: _rentCtrl),
            VLabeledField(label: 'Landlord Name', controller: _landlordCtrl),
          ],
          VOtherDropdown(
            label: 'Building Description',
            options: const [
              'Flat',
              'Independent house',
              'Kothi',
              'Apartment',
              'T-Huts',
              'Any other',
            ],
            value: _building,
            onChanged: (v) {
              setState(() => _building = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Total Floors',
            options: const [
              'Only ground floor',
              'Ground to 1st',
              'Ground to 2nd',
              'Ground to 3rd',
              'Ground to 4th',
              'Any other',
            ],
            value: _totalFloors,
            onChanged: (v) {
              setState(() => _totalFloors = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Applicant Residing on Which Floor',
            options: const ['Ground', '1st', '2nd', '3rd', '4th', 'Any other'],
            value: _applicantFloor,
            onChanged: (v) {
              setState(() => _applicantFloor = v);
              _auto.poke();
            },
          ),
          VLabeledField(label: 'Land Area', controller: _landAreaCtrl),
          VOtherDropdown(
            label: 'Locality of Address',
            options: const [
              'Middle class',
              'Lower middle class',
              'Upper middle class',
              'Posh area',
              'Village area',
              'Slum locality',
              'Any other',
            ],
            value: _locality,
            onChanged: (v) {
              setState(() => _locality = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Document Shown by Met Person',
            options: const ['PAN card', 'Aadhar card', 'E-bill', 'Any other'],
            value: _document,
            onChanged: (v) {
              setState(() => _document = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Total Family Members',
            options: const ['1', '2', '3', '4', 'Joint family', 'Any other'],
            value: _familyMembers,
            onChanged: (v) {
              setState(() => _familyMembers = v);
              _auto.poke();
            },
          ),
          VOtherDropdown(
            label: 'Number of Earners',
            options: const ['1', '2', '3', '4', 'Any other'],
            value: _earners,
            onChanged: (v) {
              setState(() => _earners = v);
              _auto.poke();
            },
          ),
          VLabeledField(
            label: 'Other Observation / Verifier Comments',
            controller: _commentsCtrl,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}