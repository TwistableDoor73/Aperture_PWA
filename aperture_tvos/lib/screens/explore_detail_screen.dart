import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dpad_focusable.dart';

class ExploreDetailScreen extends StatelessWidget {
  final Function(String route) onNavigate;

  const ExploreDetailScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final gallery = Provider.of<GalleryProvider>(context);
    final activeItem = gallery.selectedItem;

    return Scaffold(
      backgroundColor: AppTheme.darkOnyx,
      body: Row(
        children: [
          // Left Sidebar Menu matching original UI image 3
          Container(
            width: 380,
            color: const Color(0xFF14171D),
            padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 36.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo Header
                Row(
                  children: [
                    const Icon(Icons.camera_alt, color: AppTheme.polarWhite, size: 36),
                    const SizedBox(width: 16),
                    Text(
                      'APERTURE',
                      style: GoogleFonts.inter(
                        fontSize: 32.0,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.polarWhite,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 64),

                // Navigation Items
                _buildSidebarItem(
                  icon: Icons.home_outlined,
                  title: 'Homepage',
                  onTap: () => onNavigate('/home'),
                  autoFocus: true,
                ),
                const SizedBox(height: 20),

                _buildSidebarItem(
                  icon: Icons.play_circle_outline,
                  title: 'Gallery Mode',
                  onTap: () => onNavigate('/gallery'),
                ),
                const SizedBox(height: 20),

                _buildSidebarItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {},
                ),

                const Spacer(),

                // Leave App
                _buildSidebarItem(
                  icon: Icons.logout,
                  title: 'Leave app',
                  onTap: () {
                    gallery.logout();
                    onNavigate('/login');
                  },
                ),
              ],
            ),
          ),

          // Main Photo Display Right Panel
          Expanded(
            child: Container(
              color: AppTheme.darkOnyx,
              padding: const EdgeInsets.all(36.0),
              child: activeItem == null
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      children: [
                        // Main Photo Container
                        Center(
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 880),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.6),
                                  blurRadius: 32,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                              image: DecorationImage(
                                image: NetworkImage(activeItem.imageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),

                        // Top Right Author Tag (Avatar + TwistableDoor73)
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundImage: NetworkImage(activeItem.authorAvatar),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  activeItem.author,
                                  style: GoogleFonts.inter(
                                    fontSize: 22.0,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.polarWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bottom Overlay Metadata Box (EXIF & Controls)
                        Positioned(
                          bottom: 20,
                          left: 40,
                          right: 40,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                            decoration: BoxDecoration(
                              color: AppTheme.slateGray.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      activeItem.title,
                                      style: GoogleFonts.inter(
                                        fontSize: 32.0,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.polarWhite,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${activeItem.cameraModel} • ${activeItem.lens} • ${activeItem.iso} • ${activeItem.aperture} • ${activeItem.shutterSpeed}',
                                      style: GoogleFonts.inter(
                                        fontSize: 22.0,
                                        color: AppTheme.softAsh,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      activeItem.resolution,
                                      style: GoogleFonts.inter(
                                        fontSize: 20.0,
                                        color: AppTheme.softAsh,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    DpadFocusable(
                                      onPressed: gallery.toggleLikeSelectedPost,
                                      borderRadius: BorderRadius.circular(18),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: activeItem.likedByCurrentUser
                                              ? Colors.redAccent.withOpacity(0.18)
                                              : Colors.black.withOpacity(0.25),
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(
                                            color: activeItem.likedByCurrentUser
                                                ? Colors.redAccent
                                                : Colors.white24,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              activeItem.likedByCurrentUser ? Icons.favorite : Icons.favorite_border,
                                              color: Colors.redAccent,
                                              size: 24,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${activeItem.likes}',
                                              style: GoogleFonts.inter(
                                                fontSize: 22.0,
                                                color: AppTheme.polarWhite,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    DpadFocusable(
                                      onPressed: () => gallery.previousPhoto(),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: const BoxDecoration(
                                          color: AppTheme.apertureBlue,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    DpadFocusable(
                                      onPressed: () => gallery.nextPhoto(),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: const BoxDecoration(
                                          color: AppTheme.apertureBlue,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.arrow_forward, color: Colors.white, size: 28),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool autoFocus = false,
  }) {
    return DpadFocusable(
      autoFocus: autoFocus,
      onPressed: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.polarWhite, size: 30),
            const SizedBox(width: 20),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 26.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.polarWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
