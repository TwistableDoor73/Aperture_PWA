import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dpad_focusable.dart';

class HomeGridScreen extends StatefulWidget {
  final Function(String route) onNavigate;

  const HomeGridScreen({super.key, required this.onNavigate});

  @override
  State<HomeGridScreen> createState() => _HomeGridScreenState();
}

class _HomeGridScreenState extends State<HomeGridScreen> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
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
    final items = gallery.items;
    final cityTime = DateFormat('h:mm a').format(gallery.currentCityDateTime);

    return Scaffold(
      backgroundColor: AppTheme.darkOnyx,
      body: FocusTraversalGroup(
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.15,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: 15,
                  itemBuilder: (context, idx) {
                    final item = items[idx % items.length];
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(item.imageUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            Positioned.fill(
              child: Padding(
                padding: AppTheme.safeZonePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Aperture',
                              style: GoogleFonts.inter(
                                fontSize: 32.0,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.polarWhite,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _buildNavTab('HOME', () => widget.onNavigate('/home')),
                            const SizedBox(width: 32),
                            _buildNavTab('EXPLORE', () {}),
                            const SizedBox(width: 32),
                            _buildNavTab('GALLERY MODE', () => widget.onNavigate('/gallery')),
                          ],
                        ),
                      ],
                    ),

                    const Spacer(),

                    Center(
                      child: Text(
                        'APERTURE',
                        style: GoogleFonts.inter(
                          fontSize: 88.0,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.polarWhite,
                          letterSpacing: 16.0,
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 32,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: Text(
                        'Let the light in',
                        style: GoogleFonts.inter(
                          fontSize: 32.0,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.softAsh,
                        ),
                      ),
                    ),

                    const Spacer(),

                    Expanded(
                      flex: 14,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 1.3,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                        ),
                        itemCount: items.length >= 4 ? 4 : items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];

                          return DpadFocusable(
                            autoFocus: index == 0,
                            onPressed: () {
                              gallery.selectIndex(index);
                              widget.onNavigate('/detail');
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.slateGray,
                                borderRadius: BorderRadius.circular(20),
                                image: DecorationImage(
                                  image: NetworkImage(item.imageUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.85),
                                    ],
                                  ),
                                ),
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 28.0,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.polarWhite,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'by ${item.author}',
                                          style: GoogleFonts.inter(
                                            fontSize: 22.0,
                                            color: AppTheme.softAsh,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.favorite, color: Colors.redAccent, size: 22),
                                            const SizedBox(width: 6),
                                            Text(
                                              item.likes >= 1000
                                                  ? '${(item.likes / 1000).toStringAsFixed(1)}k'
                                                  : '${item.likes}',
                                              style: GoogleFonts.inter(
                                                fontSize: 20.0,
                                                color: AppTheme.polarWhite,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${gallery.currentUser}',
                            style: GoogleFonts.inter(fontSize: 24.0, color: AppTheme.softAsh),
                          ),
                          DpadFocusable(
                            onPressed: gallery.nextCity,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.slateGray,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppTheme.focusGold.withOpacity(0.7)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.location_on, color: AppTheme.polarWhite, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${gallery.selectedCity} • $cityTime',
                                    style: GoogleFonts.inter(
                                      fontSize: 22.0,
                                      color: AppTheme.polarWhite,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab(String title, VoidCallback onTap, {bool autoFocus = false}) {
    return DpadFocusable(
      autoFocus: autoFocus,
      onPressed: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 24.0,
            fontWeight: FontWeight.w600,
            color: AppTheme.polarWhite,
          ),
        ),
      ),
    );
  }
}
