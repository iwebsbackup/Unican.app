import 'package:flutter/material.dart';

import '../business_visit/business_visit_screen.dart';
import '../models/assigned_address.dart';
import 'verification_address_screen.dart';

/// Single place that picks the flow from the admin's visit tag.
Widget buildVerificationFlow(AssignedAddress address) {
  if (address.isBusinessVisit) {
    return BusinessVisitScreen(assignedAddress: address);
  }
  return VerificationAddressScreen(assignedAddress: address);
}
