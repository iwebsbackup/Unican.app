import 'package:flutter/material.dart';

import '../models/verification_case.dart';
import '../verification/verification_media_screen.dart';
import 'business_final_screen.dart';

/// 4 geo-tagged photos (business flow), then final screen.
class BusinessPhotosScreen extends StatelessWidget {
  final VerificationCase verificationCase;
  final int draftStep;

  const BusinessPhotosScreen({
    super.key,
    required this.verificationCase,
    required this.draftStep,
  });

  @override
  Widget build(BuildContext context) {
    return VerificationMediaScreen(
      verificationCase: verificationCase,
      minPhotos: 4,
      draftStep: draftStep,
      onContinue: (ctx) {
        Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) =>
                BusinessFinalScreen(verificationCase: verificationCase),
          ),
        );
      },
    );
  }
}
