import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/user_profile.dart';
import '../theme/wear_theme.dart';

class WearableProfileScreen extends StatelessWidget {
  const WearableProfileScreen({
    super.key,
    required this.user,
    required this.isLoadingUser,
    required this.onOpenSensors,
    required this.onOpenQr,
  });

  final UserProfile user;
  final bool isLoadingUser;
  final VoidCallback onOpenSensors;
  final VoidCallback onOpenQr;

  @override
  Widget build(BuildContext context) {
    final likesText = _formatCompact(user.likes);
    final followersText = _formatCompact(user.followers);

    return Container(
      key: const ValueKey('profile-screen'),
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: WearTheme.cardSurface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 336,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aperture',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: WearTheme.polarWhite,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              CircleAvatar(
                radius: 56,
                backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                backgroundColor: WearTheme.softSurface,
                child: user.avatarUrl.isEmpty
                    ? const Icon(Icons.person, color: WearTheme.softGray, size: 36)
                    : null,
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  if (isLoadingUser)
                    Text(
                      'Conectando con movil...',
                      style: GoogleFonts.inter(
                        color: WearTheme.softGray,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    user.fullName,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: WearTheme.softGray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    user.username,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      color: WearTheme.polarWhite,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Perfil conectado',
                    style: GoogleFonts.inter(
                      color: WearTheme.softGray,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatPill(
                    icon: Icons.favorite_border,
                    iconColor: WearTheme.heartRed,
                    label: 'Likes',
                    value: likesText,
                  ),
                  const SizedBox(width: 8),
                  _StatPill(
                    icon: Icons.person_outline,
                    iconColor: WearTheme.statusBlue,
                    label: 'Seguidores',
                    value: followersText,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundActionButton(
                      onPressed: onOpenSensors,
                      icon: Icons.photo_camera_outlined,
                      semantic: 'Abrir sensores',
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: onOpenQr,
                      child: Container(
                        height: 44,
                        width: 44,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: WearTheme.softSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: QrImageView(
                          data: user.profileUrl,
                          version: QrVersions.auto,
                          backgroundColor: Colors.white,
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatCompact(int value) {
    if (value >= 1000000) {
      return '+${(value / 1000000).toStringAsFixed(0)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}k';
    }
    return value.toString();
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: WearTheme.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  color: WearTheme.softGray,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  color: WearTheme.polarWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.onPressed,
    required this.icon,
    required this.semantic,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String semantic;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantic,
      button: true,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: WearTheme.softSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white, size: 26),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
