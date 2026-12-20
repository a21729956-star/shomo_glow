import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../classes/store_items.dart';
import '../firebase/shomo_firebase.dart';
import '../pages/about_page.dart';
import '../pages/category_page.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  قطع الرئيسية
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║  الشريحة زي السكرين بالضبط:                 ║
// ║  [ موبايل فيه الصورة ]  [ الكلام + الزر ]   ║
// ╚══════════════════════════════════════════╝

class PhoneBanner extends StatelessWidget {
  final BannerSlide slide;
  final VoidCallback onTap;

  const PhoneBanner({super.key, required this.slide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = slide.background;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          // ── خطوط طولية خفيفة زي الصورة (في الشرائح الفاتحة بس) ──
          painter: _StripesPainter(
            color: bg,
            show: slide.badge == null,
          ),
          child: switch (slide.layout) {
            BannerLayout.phone => _phoneLayout(),
            BannerLayout.split => _fullLayout(),
            BannerLayout.fullImage => _imageLayout(),
          },
        ),
      ),
    );
  }

  // ┌──── ١) الشريحة الأولى: موبايل + كلام ────┐
  Widget _phoneLayout() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 16, 22),
        child: Row(
          children: [
            Expanded(
              flex: 11,
              child: Center(child: PhoneFrame(image: slide.image)),
            ),
            const SizedBox(width: 14),
            Expanded(flex: 10, child: _BannerText(slide: slide)),
          ],
        ),
      );

  // ┌──── ٣) الصورة كاملة + الكلام والزر فوقها ────┐
  Widget _imageLayout() => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(slide.image, fit: BoxFit.cover),
          // ── تدرج غامق لوطا باش الكلام يبان ──
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.65),
                ],
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 24,
            child: _BannerText(slide: slide, color: Colors.white),
          ),
        ],
      );

  // ┌──── ٢) باقي الشرائح: الصورة كاملة + الكلام جنبها ────┐
  Widget _fullLayout() => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── الصورة أعرض (تقريبا ٦٠٪) ──
          Expanded(
            flex: 14,
            child: Image.asset(slide.image, fit: BoxFit.cover),
          ),
          Expanded(
            flex: 9,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 22, 10, 22),
              // ── لو الكلام ما ساعش، يصغر شوية بروحه ──
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 150,
                  child: _BannerText(slide: slide),
                ),
              ),
            ),
          ),
        ],
      );
}

// ╔══════════ رسم الخلفية المخططة ══════════╗
class _StripesPainter extends CustomPainter {
  final Color color;
  final bool show;
  const _StripesPainter({required this.color, required this.show});

  @override
  void paint(Canvas canvas, Size size) {
    // ── اللون الأساسي ──
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    if (!show) return;

    // ── خطوط أغمق شوية كل 22 بكسل ──
    final stripe = Paint()..color = Color.lerp(color, Colors.black, 0.05)!;
    for (double x = 0; x < size.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 11, size.height), stripe);
    }
  }

  @override
  bool shouldRepaint(covariant _StripesPainter old) =>
      old.color != color || old.show != show;
}

// ╔══════════ إطار الموبايل ══════════╗
class PhoneFrame extends StatelessWidget {
  final String image;
  const PhoneFrame({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 9 / 18,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 18,
              offset: Offset(4, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(image, fit: BoxFit.cover),
              // ── النوتش فوق ──
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 44,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ╔══════════ الكلام + الزر ══════════╗
class _BannerText extends StatelessWidget {
  final BannerSlide slide;
  final Color? color; // ← لون الكلام (لو null ياخذ لون الشريحة)
  const _BannerText({required this.slide, this.color});

  @override
  Widget build(BuildContext context) {
    final isOffer = slide.badge != null;
    final textColor = color ?? slide.textColor;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── الشارة (في العروض بس) ──
        if (isOffer)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: slide.buttonColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              slide.badge!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 12,
              ),
            ),
          ),

        // ── العنوان ──
        Text(
          slide.title,
          style: ShomoFonts.serif(
            color: textColor,
            size: isOffer ? 34 : 30,
            weight: isOffer ? FontWeight.w700 : FontWeight.w500,
            italic: !isOffer, // ← العادية مائلة زي "From Maker to Brand Owner"
            letterSpacing: isOffer ? 2 : 0,
          ),
        ),
        const SizedBox(height: 12),

        // ── الكلام الصغير ──
        Text(
          slide.subtitle,
          style: ShomoFonts.caps(
            color: textColor.withValues(alpha: 0.8),
            underline: !isOffer, // ← زي "READ NOW ON THE BLOG"
          ),
        ),
        const SizedBox(height: 18),

        // ── الزر ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: slide.buttonColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            slide.buttonText,
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║  تصميم الوردة:                                 ║
// ║  ┌─────────────────────────────┐               ║
// ║  │   صورة كبيرة (خلفية فوق)     │               ║
// ║  │                 ✿ صورة ✿     │ ← شكل مموّج    ║
// ║  │ Hand-poured Matcha Candle    │               ║
// ║  │ Collection   (شريط أخضر)    │               ║
// ║  └─────────────────────────────┘               ║
// ╚══════════════════════════════════════════════╝

class MatchaBand extends StatelessWidget {
  final String backgroundImage; // ← الصورة الكبيرة فوق
  final String featureImage; // ← الصورة داخل الوردة
  final String subtitle;
  final String title;
  final double imageHeight; // ← طول الصورة الكبيرة
  final double flowerSize; // ← حجم الوردة
  final Color bandColor; // ← لون الشريط تحت الصورة
  final Color textColor; // ← لون الكلام في الشريط

  const MatchaBand({
    super.key,
    required this.backgroundImage,
    required this.featureImage,
    required this.subtitle,
    required this.title,
    this.imageHeight = 380,
    this.flowerSize = 210,
    this.bandColor = ShomoColors.sage,
    this.textColor = ShomoColors.cream,
  });

  // ── طول الشريط البيج تحت الصورة ──
  static const double _bandHeight = 190;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: imageHeight + _bandHeight,
      child: Stack(
        children: [
          // ┌──── ١) الصورة الكبيرة فوق ────┐
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imageHeight,
            child: Image.asset(backgroundImage, fit: BoxFit.cover),
          ),

          // ┌──── ٢) الشريط البيج ────┐
          Positioned(
            top: imageHeight,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              // ── أخضر ماتشا متدرج بدل البيج ──
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bandColor, Color.lerp(bandColor, Colors.black, 0.25)!],
                ),
              ),
            ),
          ),

          // ┌──── ٣) الكلام في الشريط ────┐
          Positioned(
            left: 20,
            right: 20,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: ShomoFonts.serif(
                    size: 19,
                    weight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: textColor.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: ShomoFonts.script(size: 56, color: textColor),
                ),
              ],
            ),
          ),

          // ┌──── ٤) الوردة: نصها على الصورة ونصها على الشريط ────┐
          Positioned(
            top: imageHeight - flowerSize * 0.6,
            right: 18,
            width: flowerSize,
            height: flowerSize,
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 18)],
              ),
              child: ClipPath(
                clipper: const ScallopClipper(),
                child: Image.asset(featureImage, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ قص الصورة على شكل وردة مموّجة ══════════╗
class ScallopClipper extends CustomClipper<Path> {
  final int bumps; // ← عدد الموجات
  const ScallopClipper({this.bumps = 12});

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final depth = radius * 0.08; // ← عمق الموجة

    final path = Path();
    const steps = 360;
    for (var i = 0; i <= steps; i++) {
      final t = 2 * math.pi * i / steps;
      // ── نصف القطر يطلع وينزل حسب الزاوية ──
      final r = radius - depth * (1 - math.cos(bumps * t)) / 2;
      final point = center + Offset(r * math.cos(t), r * math.sin(t));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant ScallopClipper old) => old.bumps != bumps;
}

// ╔══════════════════════════════════════════╗
// ║   قطع About اللي نستعملوها في مكانين:        ║
// ║   الرئيسية + صفحة More About Us             ║
// ╚══════════════════════════════════════════╝

// ┌──────────── ١) حروف ABOUT US الكبيرة + النجوم ✦ ────────────┐
class AboutHeading extends StatelessWidget {
  final String intro; // ← الجملة الصغيرة على اليمين
  final double size; // ← حجم الحروف

  const AboutHeading({super.key, required this.intro, this.size = 76});

  @override
  Widget build(BuildContext context) {
    final letters = ShomoFonts.serif(
      size: size,
      weight: FontWeight.w600,
      height: 0.9,
      color: ShomoColors.ghost,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ABOUT', style: letters),
            Text('US', style: letters),
          ],
        ),

        // ── النجوم الصغيرة على الحروف ──
        Positioned(left: size * 0.95, top: size * 0.28, child: _Sparkle(size * 0.24)),
        Positioned(left: size * 0.42, top: size * 1.22, child: _Sparkle(size * 0.2)),

        // ── الجملة الصغيرة جنب US ──
        Positioned(
          left: size * 1.55,
          right: 0,
          top: size * 0.98,
          child: Text(
            intro,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: ShomoColors.espresso.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double size;
  const _Sparkle(this.size);

  @override
  Widget build(BuildContext context) => Text(
        '✦',
        style: TextStyle(fontSize: size, color: ShomoColors.taupe, height: 1),
      );
}

// ┌──────────── ٢) القوس + البنات راسهم طالع منه ────────────┐
//   القوس البيج ورا، والصورة المقصوصة (بلا خلفية) قدامه،
//   فالروس تطلع فوق القوس زي التصميم بالضبط.
class ArchImage extends StatelessWidget {
  final String image; // ← صورة PNG بلا خلفية
  final double? height; // ← الطول كامل (null = ياخذ المكان اللي عطيناه)
  final double archRatio; // ← قداش من الطول ياخذ القوس (0.75 = ثلاث أرباع)
  final bool block; // ← true = مربع جنبه مايل، false = قوس
  final bool wide; // ← true = القوس ياخذ العرض كامل (أكبر)

  const ArchImage({
    super.key,
    required this.image,
    this.height = 260,
    this.archRatio = 0.75,
    this.block = false,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: LayoutBuilder(
        builder: (_, box) {
          final w = box.maxWidth;
          final height = box.maxHeight;
          // ── طول الصورة الحقيقي على الشاشة (نسبة الصورة = 785/829) ──
          final imageHeight = math.min(height, w / (785 / 829));
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // ── القوس البيج (ورا) ──
              Positioned(
                left: wide ? 0 : w * 0.06,
                right: (block || wide) ? 0 : w * 0.06,
                bottom: 0,
                height: imageHeight * archRatio,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [ShomoColors.beige, ShomoColors.linen],
                    ),
                    // ── مربع: بس الزاوية اللي فوق على اليسار مدوّرة ──
                    // ── قوس: الفوق كله مدوّر ──
                    borderRadius: block
                        ? BorderRadius.only(
                            topLeft: Radius.circular(w * 0.32))
                        : BorderRadius.vertical(top: Radius.circular(w)),
                  ),
                ),
              ),

              // ── البنات (قدام) — راسهم طالع فوق القوس ──
              Positioned.fill(
                child: Image.asset(
                  image,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ┌──────────── ٣) الزر الخشبي (MORE ABOUT US →) ────────────┐
class WoodPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const WoodPillButton({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShomoColors.walnut,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: ShomoFonts.caps(
                  size: 11,
                  color: ShomoColors.cream,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_right_alt,
                  color: ShomoColors.cream, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║  قسم About تحت الشريط في الرئيسية:              ║
// ║                                                ║
// ║  [ الفوّاحة ]   [ ABOUT US ]   [ الكبريت ]      ║
// ║   كلام بس      البنات + زر     كلام بس         ║
// ║                                                ║
// ║  الثلاثة صغار جنب بعض، وتضغط على أي واحد يكبر  ║
// ╚══════════════════════════════════════════════╝

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  // ── المقاس الأصلي للكارت (يتصغّر بعدين باش يجوا 3 جنب بعض) ──
  static const double designWidth = 310;
  static const double designHeight = 640;

  static final List<Widget> _panels = [
    _InfoPanel(card: AboutText.diffuser, index: 1),
    const _AboutPanel(),
    _InfoPanel(card: AboutText.matches, index: 3),
  ];

  // ┌──── لما تضغط على كارت: يتفتح كبير في نافذة ────┐
  void _openBig(BuildContext context, Widget panel) {
    showDialog(
      context: context,
      barrierColor: ShomoColors.walnut.withValues(alpha: 0.55),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: FittedBox(
          child: SizedBox(
            width: designWidth,
            height: designHeight,
            child: _PanelFrame(child: panel),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // ── خلفية بيج زي التصميم ──
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 14),
      decoration: BoxDecoration(
        color: ShomoColors.beige.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // ┌──── الثلاثة جنب بعض (صغار) ────┐
          LayoutBuilder(
            builder: (_, box) {
              const gap = 8.0;
              final w = (box.maxWidth - gap * 2) / 3;
              final h = w * designHeight / designWidth;

              // ── درج: كل كارت ينزل شوية على اللي قبله ──
              final step = h * 0.10;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < _panels.length; i++) ...[
                    if (i > 0) const SizedBox(width: gap),
                    Padding(
                      // ← الأول فوق، والثاني ينزل خطوة، والثالث خطوتين
                      padding: EdgeInsets.only(
                        top: step * i,
                        bottom: step * (_panels.length - 1 - i),
                      ),
                      child: GestureDetector(
                      onTap: () => _openBig(context, _panels[i]),
                      child: SizedBox(
                        width: w,
                        height: h,
                        // ── يصغّر الكارت كامل بنفس شكله ──
                        child: FittedBox(
                          child: SizedBox(
                            width: designWidth,
                            height: designHeight,
                            child: _PanelFrame(child: _panels[i]),
                          ),
                        ),
                      ),
                    ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // ── تلميح صغير ──
          Text(
            'TAP A CARD TO VIEW',
            style: ShomoFonts.caps(size: 9, color: ShomoColors.walnut),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ إطار الكارت (ظل خفيف + زوايا) ══════════╗
class _PanelFrame extends StatelessWidget {
  final Widget child;
  const _PanelFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ShomoColors.paper,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: ShomoColors.walnut.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      // ── هيدر صغير فوق كل كارت (زي التصميم) والكارت تحته ──
      child: Column(
        children: [
          const _MiniHeader(),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ╔══════════ الهيدر الصغير: SHOMO GLOW   Menu   Cart (0) ══════════╗
class _MiniHeader extends StatelessWidget {
  const _MiniHeader();

  @override
  Widget build(BuildContext context) {
    final small = ShomoFonts.caps(size: 9.5, color: ShomoColors.espresso)
        .copyWith(letterSpacing: 0.3);

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: ShomoColors.espresso.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Text(
            'SHOMO GLOW',
            style: ShomoFonts.serif(
              size: 16,
              letterSpacing: 2,
              weight: FontWeight.w600,
              color: ShomoColors.espresso,
            ),
          ),
          const Spacer(),
          Text('Menu', style: small),
          const SizedBox(width: 14),
          Text('Cart (0)', style: small),
        ],
      ),
    );
  }
}

// ╔══════════ الكارت اللي في النص: ABOUT US ══════════╗
class _AboutPanel extends StatelessWidget {
  const _AboutPanel();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── ABOUT US + الجملة الصغيرة ──
          const SizedBox(
            height: 165,
            child: AboutHeading(intro: AboutText.intro, size: 64),
          ),
          const SizedBox(height: 18),

          // ── صورة البنات في القوس ──
          const ArchImage(
            image: AboutText.aboutCutout,
            height: 220,
            archRatio: 0.86, // ← قوس كبير (زي قوس قزح)
            wide: true, // ← القوس ياخذ العرض كامل
          ),
          const SizedBox(height: 18),

          // ── الكلام ──
          for (final p in AboutText.short) ...[
            Text(
              p,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: ShomoColors.espresso.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),

          // ── الزر: يفتح صفحة About كاملة ──
          WoodPillButton(
            text: 'MORE ABOUT US',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AboutPage()),
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ كارت الفوّاحة / الكبريت (كلام بس، بلا سعر) ══════════╗
class _InfoPanel extends StatelessWidget {
  final InfoCard card;
  final int index; // ← رقمها (01 / 03)
  const _InfoPanel({required this.card, required this.index});

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(card.image, fit: BoxFit.cover, width: double.infinity);

    // ── خلفية بيضاء زي التصميم ──
    return ColoredBox(
      color: Colors.white,
      child: switch (card.style) {
      // ┌──── الفوّاحة: الصورة فوق والكلام تحت ────┐
      InfoCardStyle.imageTop => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: image),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          card.title,
                          style: ShomoFonts.serif(
                            size: 26,
                            color: ShomoColors.espresso,
                          ),
                        ),
                      ),
                      Text(
                        card.label,
                        style: ShomoFonts.caps(
                          size: 10,
                          weight: FontWeight.w700,
                          color: ShomoColors.walnut,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _Kicker('DESCRIPTION'),
                  const SizedBox(height: 8),
                  _Body(card.description),
                ],
              ),
            ),
          ],
        ),

      // ┌──── الكبريت: الكلام فوق والصورة تحت ────┐
      InfoCardStyle.textTop => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── الكلام على اليمين زي التصميم ──
                  Padding(
                    padding: const EdgeInsets.only(left: 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Kicker(card.label),
                        const SizedBox(height: 8),
                        _Body(card.description),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '0$index / 03',
                    style: ShomoFonts.caps(size: 9, color: ShomoColors.taupe),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card.title,
                    style: ShomoFonts.serif(size: 32, color: ShomoColors.espresso),
                  ),
                ],
              ),
            ),
            Expanded(child: image),
          ],
        ),
    },
    );
  }
}

// ── عنوان صغير بحروف كبيرة ──
class _Kicker extends StatelessWidget {
  final String text;
  const _Kicker(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: ShomoFonts.caps(
          size: 9.5,
          weight: FontWeight.w700,
          color: ShomoColors.espresso,
        ),
      );
}

// ── الكلام العادي ──
class _Body extends StatelessWidget {
  final String text;
  const _Body(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.55,
          color: ShomoColors.espresso.withValues(alpha: 0.85),
        ),
      );
}

// ╔══════════════════════════════════════════════╗
// ║   Shop by category                             ║
// ║                                                ║
// ║   ~(CANDLES)~~~~                               ║
// ║                 ~~~(DIFFUSERS)~                ║
// ║   ~(OILS)~~~~~                                 ║
// ║                 ~~~(MATCHES)~~                 ║
// ║                                                ║
// ║   أشكال بيضاوية (يسار/يمين نازلة) + خطوط مموجة   ║
// ║   تضغط على وحدة ← تفتح صفحة القسم               ║
// ║                                                ║
// ║   🔥 الأقسام تتقرا من Firestore: Categorie        ║
// ║   (فاضي؟ نعرضو الأربعة الجاهزين)                 ║
// ╚══════════════════════════════════════════════╝

class CategoryOvals extends StatefulWidget {
  const CategoryOvals({super.key});

  @override
  State<CategoryOvals> createState() => _CategoryOvalsState();
}

class _CategoryOvalsState extends State<CategoryOvals> {
  // القائمة لتخزين المستندات //
  List<QueryDocumentSnapshot> data = [];
  bool isloading = true;

  // الاشتراك: يسمع أي تغيير في Firestore (إضافة/تعديل/حذف) //
  StreamSubscription<QuerySnapshot>? subscription;

  // دالة لجلب البيانات من Firestore (وتتحدث بروحها) //
  void getData() {
    subscription = FirebaseFirestore.instance
        .collection('Categorie')
        .snapshots()
        .listen((querySnapshot) {
      data = querySnapshot.docs;
      isloading = false;
      if (mounted) setState(() {}); // إعادة بناء الواجهة //
    }, onError: (e) {
      debugPrint("Failed to get data: $e");
      isloading = false;
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    getData(); // استدعاء الدالة عند بداية الصفحة //
  }

  @override
  void dispose() {
    subscription?.cancel(); // ← نوقفو السماع
    super.dispose();
  }

  // ── المستندات ← كائنات ShopCategory (نفس الشكل بالزبط) ──
  List<ShopCategory> get categories => data.isEmpty
      ? CategoryList.all
      : [
          for (final d in data)
            ShopCategory.fromMap(d.data() as Map<String, dynamic>)
        ];

  void _open(BuildContext context, ShopCategory c) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CategoryPage(category: c)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isloading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: Text("loading............")),
      );
    }
    final cats = categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ┌──── العنوان ────┐
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            'Shop by category',
            style: ShomoFonts.serif(size: 40, color: ShomoColors.espresso),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            'Tap a shape to explore',
            style: TextStyle(
              fontSize: 14,
              color: ShomoColors.espresso.withValues(alpha: 0.7),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ┌──── الأشكال ────┐
        LayoutBuilder(
          builder: (_, box) {
            final w = box.maxWidth;
            final ow = w * 0.42; // ← عرض الشكل البيضاوي
            final oh = ow * 1.33; // ← طوله
            final leftX = w * 0.05;
            final rightX = w * 0.53;

            // ── مكان كل شكل: (يسار، فوق) — اليمين نازل شوية ──
            final spots = <Offset>[
              for (var i = 0; i < cats.length; i++)
                Offset(
                  i.isEven ? leftX : rightX,
                  (i ~/ 2) * oh * 1.08 + (i.isOdd ? oh * 0.25 : 0),
                ),
            ];
            final height = spots.isEmpty
                ? 0.0
                : spots.map((s) => s.dy).reduce((a, b) => a > b ? a : b) +
                    oh +
                    oh * 0.03;

            return SizedBox(
              height: height,
              child: Stack(
                children: [
                  // ── الخطوط المموجة (ورا) ──
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _WavyLines(ovalW: ow, ovalH: oh, spots: spots),
                    ),
                  ),

                  // ── الأشكال ──
                  for (var i = 0; i < cats.length && i < spots.length; i++)
                    Positioned(
                      left: spots[i].dx,
                      top: spots[i].dy,
                      width: ow,
                      height: oh,
                      child: _OvalCard(
                        category: cats[i],
                        onTap: () => _open(context, cats[i]),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// ╔══════════ الشكل البيضاوي (صورة + زر + اسم) ══════════╗
class _OvalCard extends StatelessWidget {
  final ShopCategory category;
  final VoidCallback onTap;
  const _OvalCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(category.image, fit: BoxFit.cover),

            // ── ظل خفيف لوطا باش الاسم يبان ──
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),

            // ── الاسم (CANDLES) ──
            // ── الاسم = زر نصي (Text button) يفتح القسم ──
            Align(
              alignment: const Alignment(0, 0.68),
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    category.label,
                    style: ShomoFonts.serif(
                      size: 17, // ← أصغر باش يبان كامل
                      weight: FontWeight.w600,
                      letterSpacing: 2.5,
                      color: Colors.white,
                    ).copyWith(
                      shadows: const [
                        Shadow(color: Colors.black38, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════ رسم الخطوط المموجة الرفيعة ══════════╗
class _WavyLines extends CustomPainter {
  final double ovalW;
  final double ovalH;
  final List<Offset> spots;

  const _WavyLines({
    required this.ovalW,
    required this.ovalH,
    required this.spots,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ShomoColors.espresso.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // ── كل صف: خط داخل من اليسار ← الشكل اليسار ← الشكل اليمين ← طالع لليمين ──
    for (var row = 0; row * 2 + 1 < spots.length; row++) {
      final l = spots[row * 2];
      final r = spots[row * 2 + 1];

      final y1 = l.dy + ovalH * 0.35; // ← نقطة على الشكل اليسار
      final y2 = r.dy + ovalH * 0.25; // ← نقطة على الشكل اليمين

      final path = Path()
        ..moveTo(0, y1 + 30)
        ..quadraticBezierTo(l.dx * 0.6, y1 - 6, l.dx + 8, y1 - 4)
        // ── من اليسار لليمين (منحنى ناعم) ──
        ..moveTo(l.dx + ovalW - 6, y1 + ovalH * 0.22)
        ..cubicTo(
          l.dx + ovalW + 20,
          y1 + ovalH * 0.18,
          r.dx - 30,
          y2 + ovalH * 0.15,
          r.dx + 6,
          y2,
        )
        // ── طالع من الشكل اليمين لآخر الشاشة ──
        ..moveTo(r.dx + ovalW * 0.45, r.dy + 2)
        ..cubicTo(
          r.dx + ovalW * 0.8,
          r.dy - 18,
          size.width - 10,
          r.dy - 10,
          size.width,
          r.dy + 30,
        );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavyLines old) =>
      old.ovalW != ovalW ||
      old.ovalH != ovalH ||
      old.spots.length != spots.length;
}


// ╔══════════════════════════════════════════════╗
// ║   قسم فيديو + كلام (Inheritance)                ║
// ║   VideoFeature (abstract) = الشكل المشترك        ║
// ║     ├─ ComingSoonVideo : الفيديو يسار            ║
// ║     └─ DeliveryVideo   : الفيديو يمين (mirror)   ║
// ║   كل ابن يحدد بس: الصور، العنوان، والكلام جنبه   ║
// ╚══════════════════════════════════════════════╝

abstract class VideoFeature extends StatelessWidget {
  const VideoFeature({super.key});

  // ┌──── اللي يتبدل من ابن لابن ────┐
  bool get mirror; // ← true = الفيديو على اليمين
  String get poster; // ← صورة ثابتة من الفيديو
  String get video; // ← الفيديو الكامل بالصوت
  String get kicker; // ← الكلمة الصغيرة فوق
  String get title; // ← العنوان بخط اليد
  Widget side(BuildContext context); // ← الكلام اللي جنب الفيديو

  static final soft = ShomoColors.espresso.withValues(alpha: 0.75);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = w * 1.33;
    double? at(bool here, double v) => here ? v : null; // ← يسار ولا يمين

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          // ١) الفيديو في شكل متموج
          Positioned(
            left: at(!mirror, 0),
            right: at(mirror, 0),
            top: h * 0.26,
            width: w * 0.50,
            height: h * 0.70,
            child: ShomoPreviewVideo(
                poster: poster, full: video, clipper: _BlobClipper(mirror: mirror)),
          ),
          // ٢) العنوان فوق الفيديو
          Positioned(
            left: at(!mirror, 22),
            right: at(mirror, 22),
            top: h * 0.03,
            child: SectionHeading(kicker, title,
                size: mirror ? 36 : 40,
                align: mirror ? CrossAxisAlignment.end : CrossAxisAlignment.start),
          ),
          // ٣) الخطوط الرفيعة
          Positioned.fill(
            child: IgnorePointer(
                child: CustomPaint(painter: _OfferLinesPainter(mirror: mirror))),
          ),
          // ٤) الكلام في الجهة الثانية
          Positioned(
            left: at(mirror, 16),
            right: at(!mirror, 16),
            top: h * 0.29,
            width: w * 0.42,
            child: side(context),
          ),
        ],
      ),
    );
  }
}

// ┌──── ابن ١: عرض جاي قريبا ────┐
class ComingSoonVideo extends VideoFeature {
  const ComingSoonVideo({super.key});

  @override
  bool get mirror => false;
  @override
  String get poster => ShomoImages.boxPoster;
  @override
  String get video => ShomoImages.boxVideo;
  @override
  String get kicker => 'EXCLUSIVE';
  @override
  String get title => 'Coming Soon';

  @override
  Widget side(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('Something special is on its way',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, height: 1.3, color: VideoFeature.soft)),
        const SizedBox(height: 8),
        Text('A Special\nOffer',
            textAlign: TextAlign.right,
            style: ShomoFonts.serif(size: 36, height: 1.0, color: ShomoColors.espresso)),
        const SizedBox(height: 12),
        Text('Our exclusive gift box is almost here. Be the first to know.',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, height: 1.6, color: VideoFeature.soft)),
        const SizedBox(height: 18),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: ShomoColors.espresso,
            side: const BorderSide(color: ShomoColors.espresso),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          ),
          onPressed: () => showSnack(context, 'We will let you know ✨'),
          child: Text('Notify me',
              style: ShomoFonts.serif(size: 18, color: ShomoColors.espresso)),
        ),
      ],
    );
  }
}

// ┌──── ابن ٢: وصول طلبيتك (مقلوب) ────┐
class DeliveryVideo extends VideoFeature {
  const DeliveryVideo({super.key});

  @override
  bool get mirror => true;
  @override
  String get poster => ShomoImages.deliveryPoster;
  @override
  String get video => ShomoImages.deliveryVideo;
  @override
  String get kicker => 'ON ARRIVAL';
  @override
  String get title => 'Your Order Is Here';

  @override
  Widget side(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('When your order arrives',
            style: TextStyle(fontSize: 13, height: 1.3, color: VideoFeature.soft)),
        const SizedBox(height: 8),
        Text("We'll Let\nYou Know",
            style: ShomoFonts.serif(size: 34, height: 1.0, color: ShomoColors.espresso)),
        const SizedBox(height: 14),
        _way(Icons.call_outlined, 'A phone call', 'to your number'),
        const SizedBox(height: 10),
        _way(Icons.mail_outline, 'An email', 'with your order details:'),
        const SizedBox(height: 8),
        // ── كرت صغير زي الإيصال ──
        Container(
          margin: const EdgeInsets.only(left: 30),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            color: ShomoColors.linen,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: ShomoColors.taupe.withValues(alpha: 0.5), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SHOMO GLOW',
                  style: ShomoFonts.caps(size: 8, color: ShomoColors.taupe)
                      .copyWith(letterSpacing: 3)),
              const SizedBox(height: 6),
              for (final t in const ['Order number', 'Total price', 'Delivery info'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('•  $t',
                      style: ShomoFonts.caps(size: 10, color: ShomoColors.espresso)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ┌──── سطر: أيقونة في دائرة + عنوان + شرح ────┐
  Widget _way(IconData icon, String title, String sub) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ShomoColors.espresso, width: 0.8),
            ),
            child: Icon(icon, size: 14, color: ShomoColors.espresso),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ShomoFonts.serif(size: 16, color: ShomoColors.espresso)),
                Text(sub, style: TextStyle(fontSize: 11, color: VideoFeature.soft)),
              ],
            ),
          ),
        ],
      );
}

// ╔══════════════════════════════════════════╗
// ║   SectionHeading: كلمة صغيرة + عنوان بخط اليد ║
// ║   نستدعوه في كل الأقسام بدل ما نعاودو الكود   ║
// ╚══════════════════════════════════════════╝
class SectionHeading extends StatelessWidget {
  final String kicker, title;
  final double size;
  final Color color;
  final CrossAxisAlignment align;

  const SectionHeading(this.kicker, this.title,
      {super.key,
      this.size = 40,
      this.color = ShomoColors.espresso,
      this.align = CrossAxisAlignment.start});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text(kicker,
            style: ShomoFonts.caps(size: 10, color: ShomoColors.taupe)
                .copyWith(letterSpacing: 4)),
        const SizedBox(height: 4),
        Text(title, style: ShomoFonts.script(size: size, color: color)),
      ],
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║   ShomoPreviewVideo: صورة ثابتة من الفيديو       ║
// ║   • في الصفحة: صورة بس (ما فيش فيديو يتحمل)     ║
// ║   • ضغطة = يفتح الفيديو كامل بالصوت             ║
// ║   (هكي الصفحة خفيفة والفيديو الكبير يمشي سلس)   ║
// ╚══════════════════════════════════════════════╝

class ShomoPreviewVideo extends StatelessWidget {
  final String poster; // ← صورة من الفيديو (assets/images)
  final String full; // ← الفيديو الكامل (بالصوت)
  final CustomClipper<Path> clipper; // ← الشكل المتموج

  const ShomoPreviewVideo({
    super.key,
    required this.poster,
    required this.full,
    required this.clipper,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => _FullVideoPage(asset: full),
        ),
      ),
      child: ClipPath(
        clipper: clipper,
        child: Image.asset(poster, fit: BoxFit.cover),
      ),
    );
  }
}

// ┌──── mirror: true = نفس الشكل مقلوب (للفيديو اللي على اليمين) ────┐
class _BlobClipper extends CustomClipper<Path> {
  final bool mirror;
  const _BlobClipper({this.mirror = false});

  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    double x(double v) => mirror ? w - v : v; // ← قلب يمين/يسار
    return Path()
      ..moveTo(x(0), h * 0.06)
      ..cubicTo(x(w * 0.35), -h * 0.03, x(w * 0.78), h * 0.04, x(w * 0.93), h * 0.32)
      ..cubicTo(x(w * 1.04), h * 0.55, x(w * 0.95), h * 0.80, x(w * 0.78), h * 0.93)
      ..cubicTo(x(w * 0.58), h * 1.03, x(w * 0.22), h * 0.99, x(0), h * 0.97)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ┌──── الخطوط الرفيعة (زي التصميم) ────┐
class _OfferLinesPainter extends CustomPainter {
  final bool mirror;
  const _OfferLinesPainter({this.mirror = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // ── لو mirror: نقلبو الرسمة كاملة يمين/يسار ──
    if (mirror) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ShomoColors.espresso.withValues(alpha: 0.8);

    // خط فوق يقطع من اليسار لليمين
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.21)
        ..cubicTo(w * 0.25, h * 0.15, w * 0.45, h * 0.22, w * 0.55, h * 0.20)
        ..cubicTo(w * 0.70, h * 0.18, w * 0.75, h * 0.06, w, h * 0.04),
      pen,
    );
    // قوس ينزل في النص
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.18)
        ..cubicTo(w * 0.70, h * 0.25, w * 0.74, h * 0.45, w * 0.67, h * 0.63),
      pen,
    );
    // خط تحت
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.30, h)
        ..cubicTo(w * 0.45, h * 0.94, w * 0.55, h * 0.90, w * 0.60, h * 0.87),
      pen,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// ╔══════════ الفيديو كامل بالصوت ══════════╗
// ║  يتشغل بالصوت بس هني                     ║
// ║  ضغطة = وقف/كمل · X = سكّر (يوقف الصوت)  ║
// ╚═════════════════════════════════════════╝
class _FullVideoPage extends StatefulWidget {
  final String asset; // ← أي فيديو نبو نفتحوه كبير
  const _FullVideoPage({required this.asset});

  @override
  State<_FullVideoPage> createState() => _FullVideoPageState();
}

class _FullVideoPageState extends State<_FullVideoPage>
    with WidgetsBindingObserver {
  late final VideoPlayerController _ctrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = VideoPlayerController.asset(widget.asset);
    _ctrl.initialize().then((_) {
      if (!mounted) return;
      _ctrl.setVolume(1.0); // ← الصوت كامل
      _ctrl.play();
      setState(() {}); // ← مرة وحدة بس (مش كل فريم)
    });
  }

  // ── التطبيق راح للخلفية؟ نوقفو الصوت ──
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _ctrl.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose(); // ← يوقف الصوت نهائي
    super.dispose();
  }

  void _toggle() {
    _ctrl.value.isPlaying ? _ctrl.pause() : _ctrl.play();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _ctrl.value.isInitialized;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── الفيديو ──
          Center(
            child: ready
                ? GestureDetector(
                    onTap: _toggle,
                    child: AspectRatio(
                      aspectRatio: _ctrl.value.aspectRatio,
                      child: VideoPlayer(_ctrl),
                    ),
                  )
                : const CircularProgressIndicator(color: ShomoColors.sand),
          ),

          // ── علامة الوقف (تتحدث بروحها بدون ما نعاودو بناء الصفحة) ──
          if (ready)
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _ctrl,
              builder: (_, value, _) => value.isPlaying
                  ? const SizedBox.shrink()
                  : const Center(
                      child: IgnorePointer(
                        child: Icon(Icons.play_circle_outline,
                            color: Colors.white70, size: 80),
                      ),
                    ),
            ),

          // ── زر الإغلاق ──
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
          ),

          // ── شريط التقدم ──
          if (ready)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: VideoProgressIndicator(
                  _ctrl,
                  allowScrubbing: true,
                  colors: const VideoProgressColors(
                    playedColor: ShomoColors.sand,
                    bufferedColor: Colors.white24,
                    backgroundColor: Colors.white12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║   ReviewsSection: آراء الزبائن (من Firestore)  ║
// ║   collection 'reviews':                        ║
// ║     name · uid · rating (1-5) · text · createdAt ║
// ║   • أي حد داخل بحسابه يقدر يكتب رأيه           ║
// ║   • الأدمن يقدر يمسح أي رأي                    ║
// ╚══════════════════════════════════════════════╝

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  static final _reviews = FirebaseFirestore.instance.collection('reviews');

  // ┌──── رأيين تجربة (مكتوب عليهم SAMPLE) للعرض ────┐
  // الأدمن يزيدهم بضغطة، وبعدها الزبائن يزيدو آراءهم الحقيقية
  static Future<void> addSamples() async {
    const samples = [
      (5, 'The scent fills the whole room and the stone jar looks beautiful.'),
      (4, 'Lovely gift box, and the candle burns slow and clean.'),
    ];
    for (final (rating, text) in samples) {
      await _reviews.add({
        'name': 'Sample review',
        'uid': Session.currentUser.uid,
        'rating': rating,
        'text': text,
        'sample': true, // ← يبان عليه SAMPLE
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ┌──── فورم كتابة رأي ────┐
  void _write(BuildContext context) {
    final user = Session.currentUser;
    if (!user.canBuy) {
      showSnack(context, 'Please log in to write a review');
      return;
    }
    showSheet(context, const _ReviewForm());
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Session.currentUser.canManageProducts;

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 30, 6, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── العنوان + زر الكتابة ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(child: SectionHeading('KIND WORDS', 'Reviews')),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ShomoColors.walnut,
                  side: const BorderSide(color: ShomoColors.walnut),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => _write(context),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Write'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── الآراء (آخر 20، الأحدث أول) ──
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _reviews
                .orderBy('createdAt', descending: true)
                .limit(20)
                .snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                return _hint('Log in to see reviews');
              }
              if (!snap.hasData) return _hint('loading............');
              final docs = snap.data!.docs;
              if (docs.isEmpty) {
                return Row(
                  children: [
                    Expanded(child: _hint('No reviews yet — be the first ✨')),
                    if (isAdmin)
                      TextButton(
                        onPressed: addSamples,
                        child: const Text('Add 2 samples',
                            style: TextStyle(color: ShomoColors.walnut)),
                      ),
                  ],
                );
              }
              return SizedBox(
                height: 170,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _ReviewCard(
                    data: docs[i].data(),
                    onDelete: isAdmin
                        ? () => _reviews.doc(docs[i].id).delete()
                        : null,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _hint(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(t,
            style: TextStyle(
                color: ShomoColors.espresso.withValues(alpha: 0.6))),
      );
}

// ┌──── كرت رأي واحد ────┐
class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onDelete; // ← للأدمن بس
  const _ReviewCard({required this.data, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final rating = (data['rating'] as num? ?? 5).toInt().clamp(1, 5);
    final name = (data['name'] ?? 'Customer') as String;
    final text = (data['text'] ?? '') as String;
    final isSample = data['sample'] == true;

    return Container(
      width: 240,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShomoColors.beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                Icon(i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 18, color: ShomoColors.walnut),
              const Spacer(),
              if (isSample)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: ShomoColors.beige,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('SAMPLE',
                      style:
                          ShomoFonts.caps(size: 8, color: ShomoColors.walnut)),
                ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.delete_outline,
                      size: 18, color: Colors.redAccent),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              '“$text”',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: ShomoFonts.serif(
                  size: 16, italic: true, color: ShomoColors.espresso),
            ),
          ),
          Text('— $name',
              style: ShomoFonts.caps(size: 10, color: ShomoColors.taupe)),
        ],
      ),
    );
  }
}

// ┌──── فورم الرأي: نجوم + كلام ────┐
class _ReviewForm extends StatefulWidget {
  const _ReviewForm();

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  int _rating = 5;
  final _text = TextEditingController();
  bool _saving = false;

  Future<void> _send() async {
    if (_text.text.trim().isEmpty) return;
    final user = Session.currentUser;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'name': user.name.isNotEmpty ? user.name : user.email.split('@').first,
        'uid': user.uid,
        'rating': _rating,
        'text': _text.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Failed to add review: $e');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22), // ← الكيبورد تتكفل بيه showSheet
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your review',
              style: ShomoFonts.script(size: 34, color: ShomoColors.espresso)),
          const SizedBox(height: 8),
          // ── النجوم ──
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 32,
                    color: ShomoColors.walnut,
                  ),
                ),
            ],
          ),
          TextField(
            controller: _text,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'Tell us about your candle…',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ShomoColors.walnut,
                foregroundColor: ShomoColors.cream,
                shape: const StadiumBorder(),
              ),
              onPressed: _saving ? null : _send,
              child: Text(_saving ? 'Sending…' : 'Post review'),
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║   تواصل معنا                                   ║
// ║   ✎ بدّلي البيانات هني بالبيانات الحقيقية      ║
// ║   والرسائل تتسجل في collection 'messages'      ║
// ╚══════════════════════════════════════════════╝

class ShomoContact {
  ShomoContact._();
  static const phone = '+218 9X XXX XXXX'; // ✎ رقمك
  static const email = 'shomoglow@example.com'; // ✎ إيميلك
  static const instagram = '@shomo.glow'; // ✎ حسابك
  static const city = 'Tripoli, Libya'; // ✎ مدينتك
}

// ┌──── يفتح نافذة التواصل (من زر Contact us) ────┐
void showContactSheet(BuildContext context) {
  showSheet(context, const ContactSection());
}

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _message = TextEditingController();
  bool _sending = false;

  // ┌──── نسخ (رقم / إيميل) ────┐
  void _copy(String value) {
    Clipboard.setData(ClipboardData(text: value));
    showSnack(context, '$value copied');
  }

  // ┌──── إرسال رسالة لـ Firestore ────┐
  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    final user = Session.currentUser;
    if (!user.canBuy) {
      showSnack(context, 'Please log in to send a message');
      return;
    }
    setState(() => _sending = true);
    try {
      await FirebaseFirestore.instance.collection('messages').add({
        'name': user.name,
        'email': user.email,
        'uid': user.uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _message.clear();
      if (mounted) {
        showSnack(context, 'Message sent — we will reply soon ✨');
        Navigator.pop(context); // ← يسكّر النافذة
      }
    } catch (e) {
      debugPrint('Failed to send message: $e');
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const fg = ShomoColors.espresso;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading('WE’D LOVE TO HEAR FROM YOU', 'Contact Us'),
          const SizedBox(height: 14),

          // ── طرق التواصل (ضغطة = نسخ) ──
          _row(Icons.call_outlined, ShomoContact.phone, fg),
          _row(Icons.mail_outline, ShomoContact.email, fg),
          _row(Icons.camera_alt_outlined, ShomoContact.instagram, fg),
          _row(Icons.place_outlined, ShomoContact.city, fg),
          const SizedBox(height: 14),

          // ── رسالة (شفافة بإطار رفيع) ──
          TextField(
            controller: _message,
            maxLines: 3,
            cursorColor: fg,
            style: const TextStyle(fontSize: 13, color: fg),
            decoration: InputDecoration(
              hintText: 'Write us a message…',
              hintStyle: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.5)),
              filled: true,
              fillColor: fg.withValues(alpha: 0.06),
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: fg.withValues(alpha: 0.35))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: fg, width: 1.2)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ShomoColors.olive,
                foregroundColor: ShomoColors.cream,
                shape: const StadiumBorder(),
              ),
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(_sending ? 'Sending…' : 'Send message'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String value, Color fg) => InkWell(
        onTap: () => _copy(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(icon, size: 19, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(value,
                    style: TextStyle(fontSize: 14.5, color: fg)),
              ),
              Icon(Icons.copy_rounded, size: 15, color: fg.withValues(alpha: 0.5)),
            ],
          ),
        ),
      );
}

// ╔══════════════════════════════════════════╗
// ║   رحلة الطلبية — خط بأيقونات تحت الهوم       ║
// ║   طلب ← تأكيد ← توصيل ← وصل لموقعك           ║
// ║   • OrderStep: بيانات خطوة وحدة              ║
// ║   • OrderJourney: يرسم الخط (يتعاود استعماله) ║
// ╚══════════════════════════════════════════╝

class OrderStep {
  final IconData icon;
  final String title;
  final String note;
  const OrderStep(this.icon, this.title, this.note);
}

class OrderJourney extends StatelessWidget {
  // ┌──── active: كم خطوة تمت (الكل = steps.length) ────┐
  // بعدين لو زدنا تتبّع طلبيات، نبعتوله رقم الحالة بس
  final int active;
  const OrderJourney({super.key, this.active = 4});

  static const steps = [
    OrderStep(Icons.shopping_bag_outlined, 'Ordered', 'You place it'),
    OrderStep(Icons.task_alt_rounded, 'Confirmed', 'We hand-pour'),
    OrderStep(Icons.local_shipping_outlined, 'On the way', 'Out for delivery'),
    OrderStep(Icons.location_on_outlined, 'Delivered', 'At your door'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 26, 6, 10),
      child: Column(
        children: [
          const SectionHeading('FROM OUR HANDS TO YOURS', 'Your Order Journey',
              size: 36, align: CrossAxisAlignment.center),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(child: _step(i)),
            ],
          ),
        ],
      ),
    );
  }

  // ┌──── خطوة وحدة: نص خط يسار + دائرة + نص خط يمين ────┐
  Widget _step(int i) {
    final done = i < active;
    Color line(bool show, bool lit) => !show
        ? Colors.transparent
        : (lit ? ShomoColors.olive : ShomoColors.beige);

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(children: [
                Expanded(child: Container(height: 1.5, color: line(i > 0, done))),
                Expanded(
                    child: Container(
                        height: 1.5,
                        color: line(i < steps.length - 1, i + 1 < active))),
              ]),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? ShomoColors.olive : ShomoColors.cream,
                  border: Border.all(
                      color: done ? ShomoColors.olive : ShomoColors.beige,
                      width: 1.5),
                ),
                child: Icon(steps[i].icon,
                    size: 21,
                    color: done ? ShomoColors.cream : ShomoColors.taupe),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(steps[i].title,
            textAlign: TextAlign.center,
            style: ShomoFonts.serif(
                size: 15, color: ShomoColors.espresso, weight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(steps[i].note,
            textAlign: TextAlign.center,
            style: ShomoFonts.caps(size: 8, color: ShomoColors.taupe)),
      ],
    );
  }
}
