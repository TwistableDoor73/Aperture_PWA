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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gallery = Provider.of<GalleryProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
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

}

// ─── Helper data class ───────────────────────────────────────────────
class _ImageCard {
  final String src;
  final Color color;
  const _ImageCard({required this.src, required this.color});
}

// Global navigator key for context access in initState
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
