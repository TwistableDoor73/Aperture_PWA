import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/user_profile.dart';
import '../theme/wear_theme.dart';

class WearableQrScreen extends StatelessWidget {
  const WearableQrScreen({
    super.key,
    required this.user,
    required this.onBack,
  });

  final UserProfile user;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('qr-screen'),
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: const BoxDecoration(
        color: WearTheme.cardSurface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 330,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: WearTheme.polarWhite),
                  ),
                  Text(
                    'QR Perfil',
                    style: GoogleFonts.inter(
                      color: WearTheme.polarWhite,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundImage:
                        user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                    backgroundColor: WearTheme.softSurface,
                    child: user.avatarUrl.isEmpty
                        ? const Icon(Icons.person, color: WearTheme.softGray, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      user.username,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        color: WearTheme.polarWhite,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: QrImageView(
                  data: user.profileUrl,
                  version: QrVersions.auto,
                  size: 170,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Escanea desde Aperture Mobile',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: WearTheme.softGray,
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
