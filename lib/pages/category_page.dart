import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../classes/store_items.dart';
import '../firebase/shomo_firebase.dart';
import '../parts/product_parts.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  صفحة القسم
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════════╗
// ║   صفحة القسم (لما تضغط على شكل بيضاوي)          ║
// ║   • صورة وحدة جوا شكل متموج                      ║
// ║   • اسم القسم كبير فوقها + جملة تحتها             ║
// ╚══════════════════════════════════════════════╝

class CategoryPage extends StatelessWidget {
  final ShopCategory category;
  const CategoryPage({super.key, required this.category});

  // ── صورة الموجة لكل قسم (الكبريت = أول صورة كبريت) ──
  String get bannerImage => switch (category.name) {
        'Matches' => 'assets/images/img_58.jpg',
        _ => category.image,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShomoColors.cream,
      appBar: AppBar(
        backgroundColor: ShomoColors.cream,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ShomoColors.walnut,
        centerTitle: true,
        title: Text(
          category.label,
          style: ShomoFonts.serif(size: 20, letterSpacing: 4, color: ShomoColors.walnut),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          WaveBanner(title: category.name, image: bannerImage),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              category.tagline,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: ShomoColors.espresso.withValues(alpha: 0.7),
              ),
            ),
          ),
          const SizedBox(height: 26),

          // ┌──── منتجات القسم من Firestore ────┐
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'THE COLLECTION',
              style: ShomoFonts.caps(size: 11, color: ShomoColors.taupe)
                  .copyWith(letterSpacing: 3),
            ),
          ),
          const SizedBox(height: 14),
          StreamBuilder<List<Product>>(
            // ← where('category' == اسم القسم)
            stream: ProductStore().watchByCategory(category.name),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('Category products error: ${snapshot.error}');
                return _note('Could not load products');
              }
              if (!snapshot.hasData) return _note('loading............');
              final products = snapshot.data!;
              if (products.isEmpty) return _note('New pieces coming soon ✨');

              // ── شبكة: ٢ في كل صف، كل منتج صوره تتقلب ──
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 22,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (_, i) => ProductTile(product: products[i]),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── سطر كلام صغير (فاضي / تحميل / خطأ) ──
  Widget _note(String text) => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(text,
            style: TextStyle(
                color: ShomoColors.espresso.withValues(alpha: 0.6))),
      );
}

// ╔══════════ البانر المتموج (صورة وحدة) ══════════╗
// ║  مشترك: صفحة القسم + صفحة Shop               ║
class WaveBanner extends StatelessWidget {
  final String title;
  final String image;
  const WaveBanner({super.key, required this.title, required this.image});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = w * 0.82;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          // ── الصورة جوا الموجة ──
          Positioned.fill(
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Image.asset(image, fit: BoxFit.cover),
            ),
          ),

          // ── الخطوط الرفيعة ──
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _WaveLinesPainter()),
            ),
          ),

          // ── اسم القسم كبير ──
          Positioned(
            left: 18,
            bottom: h * 0.26,
            child: Text(
              title.toUpperCase(),
              style: ShomoFonts.serif(
                size: 46,
                letterSpacing: 3,
                weight: FontWeight.w300,
                color: Colors.white,
              ).copyWith(
                shadows: const [Shadow(color: Colors.black38, blurRadius: 12)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ┌──── شكل الموجة (القص) ────┐
Path _wavePath(Size s, {double dx = 0, double dy = 0}) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(0 + dx, h * 0.24 + dy)
    ..cubicTo(w * 0.22 + dx, h * 0.10 + dy, w * 0.42 + dx, h * 0.02 + dy,
        w * 0.60 + dx, h * 0.08 + dy)
    ..cubicTo(w * 0.74 + dx, h * 0.13 + dy, w * 0.80 + dx, h * 0.03 + dy,
        w * 0.92 + dx, h * 0.12 + dy)
    ..lineTo(w + dx, h * 0.20 + dy)
    ..lineTo(w + dx, h * 0.84 + dy)
    ..cubicTo(w * 0.82 + dx, h * 0.96 + dy, w * 0.66 + dx, h * 0.78 + dy,
        w * 0.48 + dx, h * 0.86 + dy)
    ..cubicTo(w * 0.30 + dx, h * 0.95 + dy, w * 0.12 + dx, h * 0.82 + dy,
        0 + dx, h * 0.88 + dy)
    ..close();
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _wavePath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ┌──── الخطوط الرفيعة (زي التصميم) ────┐
class _WaveLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = Colors.black45;

    // نسخة من الشكل مزحزحة شوية
    canvas.drawPath(_wavePath(size, dx: 10, dy: -8), pen);

    // خط متموج يقطع الصورة
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..cubicTo(w * 0.25, h * 0.48, w * 0.45, h * 0.80, w * 0.65, h * 0.66)
        ..cubicTo(w * 0.80, h * 0.56, w * 0.90, h * 0.72, w, h * 0.64),
      pen,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
