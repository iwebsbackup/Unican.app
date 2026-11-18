import '../models/verification_case.dart';

/// Builds the generated remarks for an untraced Business Visit.
String buildBusinessUntracedRemarks(VerificationCase c) {
  return 'Visited at given address (${c.address}) we found that address was '
      'difficult to trace due to “${c.reasonOfUntraced}” and '
      '“${c.requireToTrace}”, so we made a call to applicant but at visit '
      'time applicant “${c.callingResponse}”. We also met with some local '
      'person in same locality but they are not able to guide the address. '
      'Our last visit is “${c.lastLocation}”.';
}

/// Office profile remarks: traced, company does not exist at address.
String buildBusinessCompanyNotExistRemarks(VerificationCase c) {
  final note = c.bvComments.trim().isEmpty
      ? ''
      : '\n\nNote: ${c.bvComments.trim()}';
  return 'Visited at given address (${c.address}) found that address was '
      'trace then we met with neighbor (${c.bvMetNeighbours}), both are '
      'confirmed that company not exist at given address. Currently company '
      '${c.bvCurrentCompany} exist at given address. Then we call to '
      'applicant ${c.callingResponse}. Building built from '
      '${c.bvTotalFloor} and office exist at ${c.bvPremisesFloor} with an '
      'area approx. ${c.bvLandArea} in ${c.bvLocality} locality.$note';
}

/// Office profile remarks: traced, company exists, entry not allowed.
String buildBusinessEntryNotAllowedRemarks(VerificationCase c) {
  final note = c.bvComments.trim().isEmpty
      ? ''
      : '\n\nNote: ${c.bvComments.trim()}';
  return 'Visited at given address (${c.address}) found that entry not '
      'allowed then we call to applicant ${c.callingResponse}. Building '
      'built from ${c.bvTotalFloor} and premises exist at '
      '${c.bvPremisesFloor} with an area approx. ${c.bvLandArea} in '
      '${c.bvLocality} locality. Name board ‘${c.bvCurrentCompany}’. '
      'We also met with ${c.bvMetNeighbours} he ‘${c.bvCompanyConfirmation}’.'
      '$note';
}

String _bvNote(VerificationCase c) =>
    c.bvComments.trim().isEmpty ? '' : '\n\nNote: ${c.bvComments.trim()}';

/// Office profile remarks: entry allowed, colleague confirmed.
String buildBusinessColleagueConfirmedRemarks(VerificationCase c) {
  return 'Visited at given address (${c.address}) we met ${c.bvMetPerson} '
      '(${c.bvMetDesignation}) he confirmed that applicant working here as '
      'a ${c.bvApplicantDesignation} from ${c.bvTenure}. Building built from '
      '${c.bvTotalFloor} and office exist at ${c.bvPremisesFloor} with an '
      'area approx. ${c.bvLandArea} in ${c.bvLocality} locality. Name board '
      '${c.bvNameBoardSeen}. Nature of business related to '
      '${c.bvNatureOfBusiness}. Total employee are ${c.bvTotalEmployee} but '
      'at visit time employees seen are ${c.bvSeenEmployee}. Setup and '
      'activity is ${c.bvSetupActivity}. Visit time applicant '
      '${c.bvIdCard}.\n\nColleague confirmed :- we met with '
      '${c.bvColleague1} and ${c.bvColleague2} both are '
      '${c.bvColleagueDetails} applicant name and working.${_bvNote(c)}';
}

/// Office profile remarks: entry allowed, colleague not confirmed.
String buildBusinessColleagueNotConfirmedRemarks(VerificationCase c) {
  return 'Visited at given address (${c.address}) firstly we met with '
      'colleague ${c.bvColleague1} & ${c.bvColleague2} both are not '
      'confirmed applicant name and working. Then we call to applicant '
      '${c.callingResponse}. Building built from ${c.bvTotalFloor} and '
      'office exist at ${c.bvPremisesFloor} with an area approx. '
      '${c.bvLandArea} in ${c.bvLocality} locality. Name board '
      '${c.bvNameBoardSeen}. Nature of business related to '
      '${c.bvNatureOfBusiness}. Total employee are ${c.bvTotalEmployee} but '
      'at visit time employees seen are ${c.bvSeenEmployee}. Setup and '
      'activity is ${c.bvSetupActivity}.${_bvNote(c)}';
}
