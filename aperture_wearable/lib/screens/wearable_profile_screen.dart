import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import '../theme/wear_theme.dart';

class WearableProfileScreen extends StatelessWidget {
  const WearableProfileScreen({
    super.key,
    required this.user,
    required this.isLoadingUser,
    required this.onOpenQr,
    required this.onOpenSensors,
  });

  final UserProfile user;
  final bool isLoadingUser;
  final VoidCallback onOpenQr;
  final VoidCallback onOpenSensors;

  @override
  Widget build(BuildContext context) {
    final likesText = _formatCompact(user.likes);
    final followersText = _formatCompact(user.followers);

    return Container(
      key: const ValueKey('profile-screen'),
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: WearTheme.cardSurface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aperture',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: WearTheme.polarWhite,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              CircleAvatar(
                radius: 45,
                backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                backgroundColor: WearTheme.softSurface,
                child: user.avatarUrl.isEmpty
                    ? const Icon(Icons.person, color: WearTheme.softGray, size: 30)
                    : null,
              ),
              const SizedBox(height: 6),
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
                      fontSize: 11,
                      color: WearTheme.softGray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    user.username,
                    style: GoogleFonts.inter(
                      fontSize: 20,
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
              const SizedBox(height: 6),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundActionButton(
                    onPressed: onOpenQr,
                    icon: Icons.qr_code_2,
                    semantic: 'Mostrar QR del perfil',
                  ),
                  const SizedBox(width: 10),
                  _RoundActionButton(
                    onPressed: onOpenSensors,
                    icon: Icons.photo_camera_outlined,
                    semantic: 'Abrir sensores',
                  ),
                ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: WearTheme.softSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 5),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  color: WearTheme.softGray,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  color: WearTheme.polarWhite,
                  fontSize: 12,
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
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: WearTheme.softSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white, size: 22),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
