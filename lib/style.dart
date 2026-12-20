import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ╔══════════════════════════════════════════════╗
// ║  الألوان + الخطوط + الصور
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   ألوان التطبيق — مكس الصورة:               ║
// ║   زيتوني + بني رمادي (taupe) + كريمي + كتان  ║
// ╚══════════════════════════════════════════╝

class ShomoColors {
  ShomoColors._(); // ← ما ينعملش منه object، يستعمل static بس

  // ┌──── الزيتوني (اللون الأساسي: الأزرار والهيدر) ────┐
  static const olive = Color(0xFF5B5A3F);
  static const oliveDark = Color(0xFF2F2E22);

  // ┌──── البني الرمادي (الشارات والأقسام) ────┐
  static const taupe = Color(0xFF8A7765);

  // ┌──── الفاتحين (الخلفيات) ────┐
  static const cream = Color(0xFFF3EEE6);
  static const linen = Color(0xFFE9E0D3); // ← خلفية الشرائح (مخطط)
  static const beige = Color(0xFFDCCFBF);
  static const sand = Color(0xFFCDB3A0); // ← شريط Collections

  // ┌──── خشبي (أزرار About) ────┐
  static const walnut = Color(0xFF4A3426);
  static const paper = Color(0xFFF4F0EA); // ← خلفية About
  static const ghost = Color(0xFFDCD3C7); // ← حروف ABOUT US الكبيرة

  // ┌──── الكتابة الغامقة ────┐
  static const espresso = Color(0xFF3B3128);

  // ┌──── الماتشا ────┐
  static const sage = Color(0xFF6E7048);
  static const sageLight = Color(0xFFDEDDCB);
}

// ╔══════════════════════════════════════════╗
// ║   الخطوط — نفس روح الصورة:                  ║
// ║   • serif أنيق للعناوين (Cormorant)          ║
// ║   • sans نظيف للكلام الصغير (Jost)           ║
// ╚══════════════════════════════════════════╝

class ShomoFonts {
  ShomoFonts._();

  // ┌──── العناوين (From Maker to Brand Owner) ────┐
  static TextStyle serif({
    double size = 26,
    Color color = Colors.black,
    FontWeight weight = FontWeight.w500,
    bool italic = false,
    double height = 1.1,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ┌──── خط اليد (Collections) ────┐
  static TextStyle script({double size = 48, Color color = Colors.black}) =>
      GoogleFonts.greatVibes(fontSize: size, color: color, height: 1);

  // ┌──── الكلام الصغير (READ NOW ON THE BLOG) ────┐
  static TextStyle caps({
    double size = 10.5,
    Color color = Colors.black,
    FontWeight weight = FontWeight.w500,
    bool underline = false,
  }) =>
      GoogleFonts.jost(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: 1.6,
        decoration: underline ? TextDecoration.underline : null,
        decorationColor: color,
      );

  // ┌──── خط التطبيق كامل ────┐
  static TextTheme textTheme(TextTheme base) => GoogleFonts.jostTextTheme(base);
}

// ╔══════════════════════════════════════╗
// ║   مسارات الصور والفيديوهات — Shomo Glow  ║
// ╚══════════════════════════════════════╝

class ShomoImages {
  ShomoImages._();

  // ┌──── أي صورة برقمها: ShomoImages.img(79) ────┐
  static const last = 120; // ← آخر رقم صورة (زيدي عليه لما تضيفي صور)

  static String img(int n) =>
      'assets/images/img_${n.toString().padLeft(2, '0')}.jpg';

  // ┌──── العكس: من المسار للرقم (img_79.jpg → "79") ────┐
  static String numberOf(String path) =>
      RegExp(r'img_(\d+)').firstMatch(path)?.group(1) ?? '';

  // ┌──── صورة البنات بلا خلفية (اللوجو + About) ────┐
  static const String aboutCutout = 'assets/images/img_83_cutout.png';

  // ┌──── خلفية شاشة الدخول ────┐
  static const String loginBg = 'assets/images/candle_bg.jpg';

  // ┌──── صور الشريط المتحرك في الرئيسية ────┐
  static final String slideLatest = img(79);      // ١) أحدث المنتجات
  static final String slideRelax = img(78);       // ٢) الصورة التانية
  static final String slideBlackFriday = img(80); // ٣) بلاك فرايدي
  static final String slideMatcha = img(20);      // ٤) عروض الماتشا

  // ┌──── الفيديوهات + صورها الثابتة ────┐
  static const String shopBanner = 'assets/images/shop_banner.jpg'; // ← بانر Shop
  static const String boxVideo = 'assets/videos/shomo_box.mp4';
  static const String deliveryVideo = 'assets/videos/shomo_delivery.mp4';
  static const String boxPoster = 'assets/images/poster_box.jpg';
  static const String deliveryPoster = 'assets/images/poster_delivery.jpg';
}

// ╔══════════════════════════════════════════╗
// ║   دوال صغيرة للمشروع كامل (بدل التكرار)     ║
// ║   showSnack : رسالة صغيرة تحت              ║
// ║   showSheet : نافذة من تحت (تطلع مع الكيبورد)║
// ╚══════════════════════════════════════════╝

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> showSheet(BuildContext context, Widget child) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: ShomoColors.cream,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(child: child),
    ),
  );
}
