import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dpad_focusable.dart';

class GalleryModeScreen extends StatefulWidget {
  final VoidCallback onExit;

  const GalleryModeScreen({super.key, required this.onExit});

  @override
  State<GalleryModeScreen> createState() => _GalleryModeScreenState();
}

class _GalleryModeScreenState extends State<GalleryModeScreen> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GalleryProvider>(context, listen: false).startSlideshow();
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gallery = Provider.of<GalleryProvider>(context);
    final activeItem = gallery.selectedItem;
    final cityTime = DateFormat('h:mm').format(gallery.currentCityDateTime);

    return Scaffold(
      backgroundColor: AppTheme.darkOnyx,
      body: GestureDetector(
        onTap: widget.onExit,
        child: Stack(
          children: [
            if (activeItem != null)
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 1000),
                  child: Image.network(
                    activeItem.imageUrl,
                    key: ValueKey(activeItem.id),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppTheme.darkOnyx,
                        child: const Center(
                          child: Icon(Icons.photo, color: AppTheme.softAsh, size: 96),
                        ),
                      );
                    },
                  ),
                ),
              ),

            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black45,
                      Colors.transparent,
                      Colors.black54,
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              top: 54.0,
              left: 96.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityTime,
                    style: GoogleFonts.inter(
                      fontSize: 96.0,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.polarWhite,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 16.0),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    gallery.selectedCity,
                    style: GoogleFonts.inter(
                      fontSize: 22.0,
                      color: AppTheme.softAsh,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            if (activeItem != null)
              Positioned(
                bottom: 54.0,
                left: 96.0,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(activeItem.authorAvatar),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activeItem.author,
                          style: GoogleFonts.inter(
                            fontSize: 28.0,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.polarWhite,
                            shadows: const [
                              Shadow(color: Colors.black87, blurRadius: 12.0),
                            ],
                          ),
                        ),
                        Text(
                          'Aperture PWA • Modo Galería Infinita',
                          style: GoogleFonts.inter(
                            fontSize: 20.0,
                            color: AppTheme.softAsh,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            Positioned(
              top: 54.0,
              right: 96.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  DpadFocusable(
                    onPressed: gallery.nextCity,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.focusGold.withOpacity(0.8)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.polarWhite, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            gallery.selectedCity,
                            style: GoogleFonts.inter(fontSize: 20.0, color: AppTheme.polarWhite),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.touch_app, color: AppTheme.softAsh, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Presiona para regresar',
                          style: GoogleFonts.inter(fontSize: 20.0, color: AppTheme.polarWhite),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
