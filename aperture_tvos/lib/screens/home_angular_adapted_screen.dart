import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dpad_focusable.dart';

/// Adapted from: /Aperture1.0/Aperture/src/app/home/home.component
/// Sections: Hero (scrolling rows + APERTURE overlay), About, Brands, Footer.
/// Change: "About Us" in navbar → "Explore" (navigates to grid).
class HomeAngularAdaptedScreen extends StatefulWidget {
  final Function(String route) onNavigate;

  const HomeAngularAdaptedScreen({super.key, required this.onNavigate});

  @override
  State<HomeAngularAdaptedScreen> createState() => _HomeAngularAdaptedScreenState();
}

class _HomeAngularAdaptedScreenState extends State<HomeAngularAdaptedScreen>
    with TickerProviderStateMixin {
  // Overlay color palette matching the Angular component
  static const List<Color> colorPool = [
    Color(0x99933BEA), // rgba(147, 51, 234, 0.6) Purple
    Color(0x99F97316), // rgba(249, 115, 22, 0.6)  Orange
    Color(0x9922C55E), // rgba(34, 197, 94, 0.6)   Green
    Color(0x993B82F6), // rgba(59, 130, 246, 0.6)  Blue
    Color(0x99EF4444), // rgba(239, 68, 68, 0.6)   Red
  ];

  static const List<List<String>> brandRows = [
    ['Canon', 'Fujifilm', 'Sony', 'Nikon', 'Hasselblad', 'Panasonic', 'Leica', 'Olympus', 'Pentax', 'Samsung'],
    ['Fujifilm', 'Sony', 'Figma', 'Hasselblad', 'Canon', 'Nikon', 'Leica', 'Panasonic', 'Olympus', 'Pentax'],
    ['Canon', 'Fujifilm', 'Sony', 'Figma', 'Hasselblad', 'Nikon', 'Leica', 'Panasonic', 'Olympus', 'Pentax'],
    ['Fujifilm', 'Sony', 'Figma', 'Hasselblad', 'Canon', 'Nikon', 'Leica', 'Panasonic', 'Olympus', 'Pentax'],
  ];

  // Fallback image pool (assets/omg/ equivalent)
  static const List<String> fallbackImages = [
    'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1514565131-fce0801e5785?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1502082553048-f009c37129b9?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1518837695005-2083093ee35b?q=80&w=600&auto=format&fit=crop',
  ];

  late final List<AnimationController> _rowControllers;
  List<List<_ImageCard>> _rowData = []; // 4 rows of image cards
  final Random _rng = Random();
  final ScrollController _pageScrollController = ScrollController();
  int _currentSection = 0; // 0=hero, 1=explore, 2=brands
  String _lastGallerySignature = '';

  @override
  void initState() {
    super.initState();
    _rowData = List.generate(4, (rowIdx) {
      return List.generate(5, (i) {
        final imgUrl = fallbackImages[_rng.nextInt(fallbackImages.length)];
        final color = colorPool[_rng.nextInt(colorPool.length)];
        return _ImageCard(src: imgUrl, color: color);
      });
    });
    _rowControllers = List.generate(4, (i) {
      return AnimationController(
        vsync: this,
        duration: const Duration(seconds: 40),
      )..repeat();
    });
  }

  void _generateRows(List<String> images) {
    final safeImages = images.isNotEmpty ? images : fallbackImages;
    _rowData = List.generate(4, (rowIdx) {
      return List.generate(5, (i) {
        final imgUrl = safeImages[_rng.nextInt(safeImages.length)];
        final color = colorPool[_rng.nextInt(colorPool.length)];
        return _ImageCard(src: imgUrl, color: color);
      });
    });
  }

  void _syncGalleryRows(BuildContext context) {
    final gallery = Provider.of<GalleryProvider>(context, listen: false);
    final postImages = gallery.items.isNotEmpty
        ? gallery.items.map((p) => p.imageUrl).where((url) => url.trim().isNotEmpty).toList()
        : fallbackImages;
    final signature = postImages.join('|');
    if (_lastGallerySignature == signature && _rowData.isNotEmpty && _rowData.first.length == 5) {
      return;
    }

    _lastGallerySignature = signature;
    _generateRows(postImages);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncGalleryRows(context);
  }

  @override
  void dispose() {
    for (final c in _rowControllers) {
      c.dispose();
    }
    _pageScrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(int section) {
    setState(() => _currentSection = section);
    _pageScrollController.animateTo(
      section * 1080.0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final gallery = Provider.of<GalleryProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              if (_currentSection < 2) _scrollToSection(_currentSection + 1);
              return KeyEventResult.handled;
            } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              if (_currentSection > 0) _scrollToSection(_currentSection - 1);
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: ListView(
          controller: _pageScrollController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // ══════════════════════════════════════════
            // SECTION 1: HERO (Full 1080px viewport)
            // ══════════════════════════════════════════
            SizedBox(
              width: 1920,
              height: 1080,
              child: Stack(
                children: [
                  // Background scrolling image rows (opacity 0.6 like Angular)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.6,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 120),
                        child: Column(
                          children: List.generate(4, (rowIdx) {
                            return Expanded(
                              child: _buildScrollingRow(rowIdx),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  // Header bar: Login | Aperture | Explore
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 32,
                        runSpacing: 12,
                        children: [
                          DpadFocusable(
                            autoFocus: true,
                            onPressed: () {
                              if (gallery.isLoggedIn) {
                                widget.onNavigate('/explore');
                              } else {
                                widget.onNavigate('/login');
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                gallery.isLoggedIn ? gallery.currentUser : 'Login',
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  color: const Color(0xFFCCCCCC),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            'Aperture',
                            style: GoogleFonts.inter(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                          DpadFocusable(
                            onPressed: () => widget.onNavigate('/explore'),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                'Explore',
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  color: const Color(0xFFCCCCCC),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Overlay title: APERTURE (giant, centered)
                  Center(
                    child: Text(
                      'APERTURE',
                      style: GoogleFonts.inter(
                        fontSize: 240,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -5,
                      ),
                    ),
                  ),

                  // Down arrow hint at bottom
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: DpadFocusable(
                        onPressed: () => _scrollToSection(1),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 40),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ══════════════════════════════════════════
            // SECTION 2: EXPLORE (replaces "About Us")
            // ══════════════════════════════════════════
            Container(
              width: 1920,
              height: 1080,
              color: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.08),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'A portfolio? A social network? An inspo page?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "It's all of them!",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      'Discover amazing work from creators everywhere — and share your own.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.w300,
                        color: const Color(0xFFE0E0E0),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Found someone whose work inspires you? Reach out and connect!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.w300,
                        color: const Color(0xFFE0E0E0),
                      ),
                    ),
                    const SizedBox(height: 60),
                    DpadFocusable(
                      onPressed: () {
                        widget.onNavigate('/explore');
                      },
                      borderRadius: BorderRadius.circular(32),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.apertureBlue,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: const Text(
                          'Explore',
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ══════════════════════════════════════════
            // SECTION 3: TRUSTED BRANDS (#F35D00 orange)
            // ══════════════════════════════════════════
            Container(
              width: 1920,
              height: 1080,
              color: const Color(0xFFF35D00),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 40, top: 40, right: 40),
                    child: Text(
                      'We know it can be hard to figure out where to start, so here are some of our most trusted brands :)',
                      style: GoogleFonts.inter(
                        fontSize: 48,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFD3BABA),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Scrolling brand rows (4 rows, alternating directions)
                  ...List.generate(brandRows.length, (rowIdx) {
                    return Expanded(
                      child: _buildBrandRow(brandRows[rowIdx], moveRight: rowIdx.isEven),
                    );
                  }),
                  // Footer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    color: Colors.black.withValues(alpha: 0.2),
                    child: Center(
                      child: Text(
                        '© 2026 Aperture — Let the light in',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          color: Colors.white70,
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
    );
  }

  // ─── Build a single horizontally scrolling image row ───────────────
  Widget _buildScrollingRow(int rowIdx) {
    final cards = _rowData[rowIdx];
    final controller = _rowControllers[rowIdx];
    final moveRight = rowIdx.isEven;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final fraction = controller.value;
        final offset = moveRight
            ? -fraction * 1400
            : -(1.0 - fraction) * 1400;

        return ClipRect(
          child: Transform.translate(
            offset: Offset(offset, 0),
            child: SizedBox(
              width: 1800,
              child: child!,
            ),
          ),
        );
      },
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...cards.map((card) => _buildImageCard(card)),
            ...cards.map((card) => _buildImageCard(card)),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(_ImageCard card) {
    return Container(
      width: 255,
      height: 170,
      margin: const EdgeInsets.symmetric(horizontal: 34),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              card.src,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppTheme.slateGray,
                child: const Icon(Icons.image, color: Colors.white24, size: 40),
              ),
            ),
            // Color overlay (mix-blend-mode: hard-light equivalent)
            Container(color: card.color),
          ],
        ),
      ),
    );
  }

  // ─── Build a scrolling brand text row ──────────────────────────────
  Widget _buildBrandRow(List<String> brands, {required bool moveRight}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRect(
          child: AnimatedBuilder(
            animation: _rowControllers[0],
            builder: (context, child) {
              final fraction = _rowControllers[0].value;
              final offset = moveRight
                  ? -(1.0 - fraction) * 1200
                  : -fraction * 1200;
              return Transform.translate(
                offset: Offset(offset, 0),
                child: SizedBox(
                  width: 1600,
                  child: child,
                ),
              );
            },
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...brands.map((b) => _buildBrandItem(b)),
                  ...brands.map((b) => _buildBrandItem(b)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBrandItem(String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Text(
        name,
        style: const TextStyle(
          fontFamily: 'Brush Script MT',
          fontSize: 120,
          color: Colors.black,
        ),
      ),
    );
  }
}

// ─── Helper data class ───────────────────────────────────────────────
class _ImageCard {
  final String src;
  final Color color;
  const _ImageCard({required this.src, required this.color});
}

// Global navigator key for context access in initState
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
