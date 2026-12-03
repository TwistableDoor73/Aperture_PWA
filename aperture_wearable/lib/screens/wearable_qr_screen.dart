import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/constants/api_config.dart';
import '../models/user_profile.dart';
import '../theme/wear_theme.dart';

class WearableQrScreen extends StatelessWidget {
  const WearableQrScreen({super.key, required this.user, required this.onBack});

  final UserProfile user;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final profileUrl = ApiConfig.profileUrlFor(user.username);

    return Container(
      key: const ValueKey('qr-screen'),
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: const BoxDecoration(
        color: WearTheme.cardSurface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 258,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    tooltip: 'Volver al perfil',
                    icon: const Icon(
                      Icons.arrow_back,
                      color: WearTheme.polarWhite,
                      size: 16,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 30,
                      height: 30,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'QR de perfil',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: WearTheme.polarWhite,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
              const SizedBox(height: 4),
              QrImageView(
                key: const ValueKey('profile-qr'),
                data: profileUrl,
                version: QrVersions.auto,
                size: 148,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 6),
              Text(
                user.username,
                style: GoogleFonts.inter(
                  color: WearTheme.polarWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                profileUrl,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: WearTheme.softGray,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
