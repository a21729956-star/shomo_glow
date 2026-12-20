// ignore_for_file: prefer_initializing_formals
// ↑ الحقول private (_name…) وتتعبى من parameters عادية = Encapsulation مقصود

import 'package:flutter/material.dart';
import 'products.dart';
import '../pages/about_page.dart';
import '../pages/main_page.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  أقسام المتجر + السلايدات + الماتشا + About
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════╗
// ║   قسم في المتجر (Candles, Diffusers…)   ║
// ║   name لازم يطابق category في المنتج     ║
// ║   يتخزن في Firestore: Categorie         ║
// ╚══════════════════════════════════════╝

class ShopCategory {
  final String name; // ← نفس الكلمة اللي يختارها الأدمن للمنتج
  final String image; // ← صورة الشكل البيضاوي
  final String tagline; // ← جملة صغيرة في صفحة القسم

  const ShopCategory({
    required this.name,
    required this.image,
    required this.tagline,
  });

  // ── من Firestore (collection: Categorie) ──
  factory ShopCategory.fromMap(Map<String, dynamic> map) => ShopCategory(
        name: (map['name'] ?? '') as String,
        image: (map['image'] ?? 'assets/images/img_66.jpg') as String,
        tagline: (map['tagline'] ?? '') as String,
      );

  // ── لـ Firestore ──
  Map<String, dynamic> toMap() => {
        'name': name,
        'image': image,
        'tagline': tagline,
      };

  // ── الاسم بحروف كبيرة (CANDLES) ──
  String get label => name.toUpperCase();
}

// ╔══════════════════════════════════════════╗
// ║   الأقسام الأربعة (Shop by category)        ║
// ║   ← الأدمن لما يزيد منتج يختار واحد منهم     ║
// ╚══════════════════════════════════════════╝

class CategoryList {
  CategoryList._();

  static const List<ShopCategory> all = [
    ShopCategory(
      name: 'Candles',
      image: 'assets/images/img_66.jpg',
      tagline: 'Hand-poured candles for slow, calm evenings.',
    ),
    ShopCategory(
      name: 'Diffusers',
      image: 'assets/images/img_35.jpg',
      tagline: 'A soft, lasting scent for every room.',
    ),
    ShopCategory(
      name: 'Oils',
      image: 'assets/images/img_68.jpg',
      tagline: 'Pure fragrance oils, a few drops go a long way.',
    ),
    ShopCategory(
      name: 'Matches',
      image: 'assets/images/img_58.jpg',
      tagline: 'Long scented matches to light your candle the slow way.',
    ),
  ];

  // ── الأسامي بس (للقائمة في فورم الأدمن) ──
  static List<String> get names => [for (final c in all) c.name];
}

// ╔══════════════════════════════════════════╗
// ║  شرائح الصفحة الرئيسية — OOP:              ║
// ║  BannerSlide (abstract)                     ║
// ║    ├── ShopBanner   (عادية، لون فاتح)        ║
// ║    └── OfferBanner  (عروض، لون غامق + شارة)  ║
// ╚══════════════════════════════════════════╝

// ── أشكال الشريحة ──
enum BannerLayout {
  phone, // ← الصورة داخل موبايل + الكلام جنبها
  split, // ← الصورة على جنب + الكلام على جنب
  fullImage, // ← الصورة كاملة والكلام والزر فوقها
}

abstract class BannerSlide {
  final String image;
  final String title;
  final String subtitle;
  final String buttonText;

  // ← الصفحة اللي تتفتح لما تضغط (null = لسه ما انعملتش)
  final WidgetBuilder? page;

  // ← أو تبويب في الشريط اللي تحت (1 = Shop)
  final int? tab;

  const BannerSlide({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    this.page,
    this.tab,
  });

  // ── كل نوع يحدد ألوانه ──
  Color get background;
  Color get textColor;
  Color get buttonColor;

  // ── شارة فوق العنوان (null = بدون شارة) ──
  String? get badge => null;

  // ── شكل الشريحة (افتراضياً: صورة + كلام جنبها) ──
  BannerLayout get layout => BannerLayout.split;

  bool get hasPage => page != null;
}

// ┌──────────── شريحة عادية ────────────┐
class ShopBanner extends BannerSlide {
  final Color _tint;
  final Color _accent;
  final BannerLayout _layout;

  const ShopBanner({
    required super.image,
    required super.title,
    required super.subtitle,
    required super.buttonText,
    super.page,
    super.tab,
    Color tint = ShomoColors.linen,
    Color accent = ShomoColors.olive,
    BannerLayout layout = BannerLayout.split,
  })  : _tint = tint,
        _accent = accent,
        _layout = layout;

  @override
  Color get background => _tint;

  @override
  Color get textColor => ShomoColors.espresso;

  @override
  Color get buttonColor => _accent;

  @override
  BannerLayout get layout => _layout;
}

// ┌──────────── شريحة عروض (بلاك فرايدي) ────────────┐
class OfferBanner extends BannerSlide {
  final String _badge;

  const OfferBanner({
    required super.image,
    required super.title,
    required super.subtitle,
    required super.buttonText,
    super.page,
    String badge = 'SALE',
  }) : _badge = badge;

  @override
  Color get background => ShomoColors.oliveDark;

  @override
  Color get textColor => Colors.white;

  @override
  Color get buttonColor => ShomoColors.taupe;

  @override
  String? get badge => _badge;
}

// ╔══════════════════════════════════════╗
// ║   شرائح الصفحة الرئيسية (بالترتيب)      ║
// ║   page: null ← صفحتها لسه ما انعملتش    ║
// ╚══════════════════════════════════════╝

class BannerList {
  BannerList._();

  static final List<BannerSlide> homeSlides = [
    // ١) img_79 — صورة الكمبيوتر (داخل الموبايل)
    ShopBanner(
      image: ShomoImages.slideLatest,
      title: 'Shop the\nLatest\nProducts',
      subtitle: 'SHOMOGLOW.COM',
      buttonText: 'Learn More',
      layout: BannerLayout.phone, // ← الأولى داخل الموبايل
      page: (_) => const AboutPage(), // ← About Us
    ),

    // ٢) img_78
    ShopBanner(
      image: ShomoImages.slideRelax,
      title: 'Read.\nRelax.\nGlow.',
      subtitle: 'HAND-POURED CANDLES',
      buttonText: 'Shop Now',
      tab: 1, // ← يفتح تبويب Shop (كل المنتجات + فلترة + ترتيب)
    ),

    // ٣) img_80 — بلاك فرايدي
    OfferBanner(
      image: ShomoImages.slideBlackFriday,
      title: 'BLACK\nFRIDAY',
      subtitle: 'UP TO 50% OFF',
      buttonText: 'See Offers',
      page: (_) => const ProductListPage(
        title: 'BLACK FRIDAY',
        saleOnly: true, // ← التخفيضات بس
      ),
    ),

    // ٤) img_20 — الماتشا ← تفتح قسم الماتشا
    ShopBanner(
      image: ShomoImages.slideMatcha,
      title: 'Matcha\nCollection',
      subtitle: 'FRESH • GREEN • COZY',
      buttonText: 'Explore Matcha',
      tint: ShomoColors.sageLight,
      accent: ShomoColors.sage,
      layout: BannerLayout.fullImage, // ← الصورة كاملة + زر فوقها
      page: (_) => const MatchaPage(),
    ),
  ];
}

// ╔══════════════════════════════════════╗
// ║   كارت في القسم (صورة + اسم) بلا سعر     ║
// ╚══════════════════════════════════════╝

class CollectionItem {
  final String image;
  final String name;
  final String tag; // ← الكلمة الصغيرة فوق الاسم
  final double price; // ← سعره (للسلة)

  const CollectionItem({
    required this.image,
    required this.name,
    required this.tag,
    this.price = 0,
  });

  // ── يتحول لـ Product باش يدخل السلة ──
  Product toProduct({String category = 'Matcha'}) => Product(
        name: name,
        image: image,
        price: price,
        category: category,
      );
}

// ╔══════════════════════════════════════╗
// ║   القسم كامل (الماتشا وبعدين الباقيين)   ║
// ╚══════════════════════════════════════╝

class Collection {
  final String name; // ← MATCHA
  final String kicker; // ← THE MATCHA EDIT
  final String headline; // ← Matcha Candles
  final String priceLabel; // ← From 65 LYD
  final String description;
  final List<String> features; // ← Soy Wax, 45h Burn ...
  final String heroImage; // ← الصورة الكبيرة
  final String flowerImage; // ← صورة الوردة
  final List<CollectionItem> items; // ← الكروت
  final CollectionItem? signature; // ← الكارت الكبير الأخير

  const Collection({
    required this.name,
    required this.kicker,
    required this.headline,
    required this.priceLabel,
    required this.description,
    required this.features,
    required this.heroImage,
    required this.flowerImage,
    required this.items,
    this.signature,
  });
}

// ╔══════════════════════════════════════════╗
// ║   بيانات قسم الماتشا                        ║
// ║   ← الكلام والسعر والصور تبدلهم من هني بس    ║
// ╚══════════════════════════════════════════╝

class MatchaList {
  MatchaList._();


  static final Collection matcha = Collection(
    name: 'MATCHA',
    kicker: 'THE MATCHA EDIT',
    headline: 'Matcha\nCandles',

    // ── منتج واحد، سعر واحد (الكروت صوره بس) ──
    priceLabel: '65 LYD',

    description:
        'Hand-poured in small batches with natural soy wax, our matcha '
        'candles carry soft notes of green tea, bamboo leaf and warm '
        'vanilla. A calm, fresh glow made for slow mornings and quiet '
        'evenings at home.',

    features: ['Soy Wax', '45h Burn', 'Green Tea Notes'],

    heroImage: ShomoImages.img(23), // ← الصورة الكبيرة
    flowerImage: ShomoImages.img(25), // ← داخل الوردة

    // ┌──── كروت الماتشا (بلا أسعار) ────┐
    items: [
      CollectionItem(image: ShomoImages.img(20), tag: 'NO. 01', name: 'Matcha Date'),
      CollectionItem(image: ShomoImages.img(22), tag: 'NO. 02', name: 'City Matcha'),
      CollectionItem(image: ShomoImages.img(24), tag: 'NO. 03', name: 'Matcha Pour'),
      CollectionItem(image: ShomoImages.img(26), tag: 'NO. 04', name: 'Matcha To-Go'),
    ],

    // ┌──── الكارت الكبير الأخير (صورة ٨٢) ────┐
    signature: CollectionItem(
      image: ShomoImages.img(82),
      tag: 'THE SIGNATURE',
      name: 'Matcha Candle',
      price: 65, // ← نفس السعر
    ),
  );
}

// ╔══════════════════════════════════════════╗
// ║  كارت تعريفي (صورة + كلام) — بلا سعر وبلا زر ║
// ║  نستعمله للفوّاحة (Diffuser) والكبريت        ║
// ╚══════════════════════════════════════════╝

enum InfoCardStyle {
  imageTop, // ← الصورة فوق والكلام تحت (الفوّاحة)
  textTop, // ← الكلام فوق والصورة تحت (الكبريت)
}

class InfoCard {
  final String image;
  final String title;
  final String label; // ← كلمة صغيرة (NEW / SCENTED MATCHES)
  final String description;
  final InfoCardStyle style;

  const InfoCard({
    required this.image,
    required this.title,
    required this.label,
    required this.description,
    this.style = InfoCardStyle.imageTop,
  });
}

// ╔══════════════════════════════════════════╗
// ║   كلام قسم About + الكارتين اللي جنبه       ║
// ║   ← أي كلام تبي تبدله، بدّله من هني بس      ║
// ╚══════════════════════════════════════════╝

class AboutText {
  AboutText._();

  // ┌──── صورة البنات بلا خلفية (باش الروس تطلع من القوس) ────┐
  static const String aboutCutout = ShomoImages.aboutCutout;

  // ┌──── الجملة الصغيرة جنب ABOUT US ────┐
  static const String intro =
      'At Shomo Glow, a candle is more than light. It is a small ritual '
      'that turns an ordinary evening into a calm one.';

  // ┌──── الكلام تحت الصورة (في الرئيسية) ────┐
  static const List<String> short = [
    'Every candle is poured by hand in small batches, with natural wax '
        'and scents chosen with care.',
    'Whether it is a gift or a quiet moment for yourself, we invite you '
        'to find the scent that feels like you.',
  ];

  // ┌──── الكلام الكامل (صفحة More About Us) ────┐
  static const List<String> story = [
    'We pour every candle by hand, in small batches, with natural wax and '
        'scents chosen with care. Each piece is made slowly, so it burns '
        'clean and lasts long.',
    'Our care shows in every detail, from the scent notes to the jar and '
        'the wrapping. At Shomo Glow, we make candles that feel personal, '
        'not seasonal.',
    'Whether it is a gift, a celebration or a quiet evening for yourself, '
        'we invite you to explore our collection and find the scent that '
        'feels like you.',
  ];

  // ┌──── قيمنا (صفحة More About Us) ────┐
  static const List<(String, String)> values = [
    ('Hand-poured', 'Every candle is made by hand, one at a time.'),
    ('Natural wax', 'Clean-burning soy wax, kind to your home.'),
    ('Small batches', 'Made slowly, so every detail is right.'),
  ];

  // ┌──── الكارت اليسار: الفوّاحة (٣٥) ────┐
  static final InfoCard diffuser = InfoCard(
    image: ShomoImages.img(35),
    title: 'Reed Diffuser',
    label: 'NEW',
    description:
        'A soft, lasting scent for any room. Hand-made in small batches by '
        'Shomo Glow, with natural reeds that carry the fragrance slowly '
        'through your space.',
    style: InfoCardStyle.imageTop,
  );

  // ┌──── الكارت اليمين: الكبريت (٥٨) ────┐
  static final InfoCard matches = InfoCard(
    image: ShomoImages.img(58),
    title: 'Featured',
    label: 'SCENTED MATCHES',
    description:
        'Long matches with a soft scent, made to light your candle the slow '
        'way. The perfect finishing touch for any gift.',
    style: InfoCardStyle.textTop,
  );
}
