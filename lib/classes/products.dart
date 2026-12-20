// ignore_for_file: prefer_initializing_formals
// ↑ الحقول private (_name…) وتتعبى من parameters عادية = Encapsulation مقصود

import 'package:flutter/foundation.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  المنتجات والسلة (OOP): Product ← SaleProduct + Cart
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║  المنتج — OOP:                             ║
// ║  • Encapsulation: الحقول private + getters  ║
// ║  • Inheritance: SaleProduct يورث من Product ║
// ║  • Polymorphism: finalPrice يتغير حسب النوع ║
// ║  + toMap / fromMap للتخزين في Firestore     ║
// ╚══════════════════════════════════════════╝

// ┌──────────── الكلاس الأساسي ────────────┐
class Product {
  final String id; // ← رقم المنتج في Firestore
  final String _name;
  final String _image; // ← الصورة الأولى (الغلاف)
  final List<String> _images; // ← كل صور المنتج (يمين/يسار)
  final double _price;
  final String description;
  final String category;
  final int order; // ← ترتيب العرض (1 = أول واحد)

  const Product({
    this.id = '',
    required String name,
    required String image,
    List<String> images = const [],
    required double price,
    this.description = '',
    this.category = 'Candles',
    this.order = 99,
  })  : _name = name,
        _image = image,
        _images = images,
        _price = price;

  // ── getters (قراءة بس) ──
  String get name => _name;
  String get image => _image;
  // ── كل الصور (لو ما فيش قائمة: الصورة الوحدة) ──
  List<String> get images => _images.isEmpty ? [_image] : _images;
  double get price => _price;

  // ── تتغير في الكلاس الابن ──
  bool get hasDiscount => false;
  int get discountPercent => 0;
  double get finalPrice => _price;

  // ┌──── تحويل لـ Map (باش نخزنوه في Firestore) ────┐
  Map<String, dynamic> toMap() => {
        'name': _name,
        'image': _image,
        'images': images, // ← قائمة الصور في Firestore (Array)
        'price': _price,
        'discount': discountPercent,
        'description': description,
        'category': category,
        'order': order,
      };

  // ┌──── نبنيه من Firestore (عليه خصم؟ يرجع SaleProduct) ────┐
  factory Product.fromMap(String id, Map<String, dynamic> map) {
    final name = (map['name'] ?? '') as String;
    // ── الصور: Array في Firestore (المنتجات القديمة عندها image بس) ──
    final images = [
      for (final x in (map['images'] as List? ?? const [])) x.toString()
    ];
    final image =
        (map['image'] ?? (images.isNotEmpty ? images.first : '')) as String;
    final price = (map['price'] as num? ?? 0).toDouble();
    final discount = (map['discount'] as num? ?? 0).toInt();
    final description = (map['description'] ?? '') as String;
    final category = (map['category'] ?? 'Candles') as String;
    final order = (map['order'] as num? ?? 99).toInt();

    if (discount > 0 && discount < 100) {
      return SaleProduct(
        id: id,
        name: name,
        image: image,
        images: images,
        price: price,
        discount: discount,
        description: description,
        category: category,
        order: order,
      );
    }
    return Product(
      id: id,
      name: name,
      image: image,
      images: images,
      price: price,
      description: description,
      category: category,
      order: order,
    );
  }

  // ── تنسيق السعر ──
  static String format(double value) => '${value.toStringAsFixed(0)} LYD';
}

// ┌──────────── منتج عليه خصم (يورث من Product) ────────────┐
class SaleProduct extends Product {
  final int _discount;

  const SaleProduct({
    super.id,
    required super.name,
    required super.image,
    super.images,
    required super.price,
    required int discount,
    super.description,
    super.category,
    super.order,
  })  : assert(discount > 0 && discount < 100),
        _discount = discount;

  @override
  bool get hasDiscount => true;

  @override
  int get discountPercent => _discount;

  @override
  double get finalPrice => price * (100 - _discount) / 100;
}

// ╔══════════════════════════════════════════════╗
// ║  قائمة منتجات (السلة + المفضلة) — OOP:          ║
// ║  • Inheritance: ProductBag (abstract) هو الأب    ║
// ║      ├─ Cart      : السلة (+ المجموع)            ║
// ║      └─ Favorites : المفضلة (❤ تشغيل/إطفاء)      ║
// ║  • Singleton: نسخة وحدة من كل وحدة (instance)    ║
// ║  • Encapsulation: القائمة private                ║
// ║  • ChangeNotifier: الواجهة تتحدث وحدها           ║
// ╚══════════════════════════════════════════════╝

abstract class ProductBag extends ChangeNotifier {
  final List<Product> _items = [];

  // ── قراءة بس (ما يقدرش حد يعدّل القائمة من برا) ──
  List<Product> get items => List.unmodifiable(_items);
  int get count => _items.length;
  bool get isEmpty => _items.isEmpty;

  // ── نفس المنتج؟ (بالـ id، ولو فاضي بالاسم) ──
  static String _key(Product p) => p.id.isEmpty ? p.name : p.id;
  bool contains(Product p) => _items.any((x) => _key(x) == _key(p));

  // ── العمليات المشتركة ──
  void add(Product product) {
    _items.add(product);
    notifyListeners();
  }

  void remove(Product product) {
    _items.removeWhere((x) => _key(x) == _key(product));
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

// ┌──── مكافأة السلة: لما توصل 100 د.ل تختار وحدة ────┐
enum CartReward { discount, gift }

// ┌──── ابن ١: السلة ────┐
class Cart extends ProductBag {
  Cart._(); // ← constructor private
  static final Cart instance = Cart._();

  // ╔══ المكافأة: 100 د.ل ← خصم 10% أو هدية تختارها ══╗
  static const rewardAt = 100.0;
  static const gifts = ['Long Matches', 'Mini Candle', 'Oil Sample'];
  CartReward reward = CartReward.discount;
  String gift = gifts.first;

  double get subtotal =>
      _items.fold<double>(0, (sum, p) => sum + p.finalPrice);
  bool get unlocked => subtotal >= rewardAt;
  double get remaining => unlocked ? 0 : rewardAt - subtotal;
  double get discount =>
      unlocked && reward == CartReward.discount ? subtotal * 0.10 : 0;
  double get total => subtotal - discount;
  bool get hasGift => unlocked && reward == CartReward.gift;

  void choose(CartReward r) {
    reward = r;
    notifyListeners();
  }

  void chooseGift(String g) {
    gift = g;
    notifyListeners();
  }

  // ── بعد الطلب: السلة فاضية والمكافأة ترجع للأول ──
  @override
  void clear() {
    reward = CartReward.discount;
    gift = gifts.first;
    super.clear();
  }

  // ── في السلة نفس المنتج ممكن يتكرر: ننحّو نسخة وحدة بس ──
  @override
  void remove(Product product) {
    _items.remove(product);
    notifyListeners();
  }
}

// ┌──── ابن ٢: المفضلة ❤ ────┐
class Favorites extends ProductBag {
  Favorites._();
  static final Favorites instance = Favorites._();

  // ── ضغطة على القلب: يزيد لو مش موجود، وينحّي لو موجود ──
  bool toggle(Product product) {
    final liked = !contains(product);
    if (liked) {
      add(product);
    } else {
      remove(product);
    }
    return liked;
  }
}

// ╔══════════════════════════════════════════════╗
// ║  الطلبية (ShopOrder) — تتخزن في Firestore 'orders' ║
// ║  • بيانات الزبون: الاسم · الرقم · الإيميل · العنوان  ║
// ║  • المنتجات + المجموع + الخصم/الهدية                ║
// ║  • الإلغاء مسموح 5 ساعات بس من وقت الطلب            ║
// ╚══════════════════════════════════════════════╝

class ShopOrder {
  static const cancelWindow = Duration(hours: 5); // ← مدة الإلغاء

  final String id;
  final String uid; // ← صاحب الطلبية
  final String name, phone, email, address, note;
  final List<Map<String, dynamic>> items; // ← [{name, price}]
  final double discount, total;
  final String gift; // ← فاضي = ما فيش هدية
  final String status; // ← placed / cancelled
  final DateTime createdAt;

  const ShopOrder({
    this.id = '',
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    this.note = '',
    required this.items,
    required this.discount,
    required this.total,
    this.gift = '',
    this.status = 'placed',
    required this.createdAt,
  });

  // ┌──── من السلة ← طلبية جديدة ────┐
  factory ShopOrder.fromCart(
    Cart cart, {
    required String uid,
    required String name,
    required String phone,
    required String email,
    required String address,
    String note = '',
  }) =>
      ShopOrder(
        uid: uid,
        name: name,
        phone: phone,
        email: email,
        address: address,
        note: note,
        items: [
          for (final p in cart.items) {'name': p.name, 'price': p.finalPrice},
        ],
        discount: cart.discount,
        total: cart.total,
        gift: cart.hasGift ? cart.gift : '',
        createdAt: DateTime.now(),
      );

  // ── الإلغاء ──
  bool get isCancelled => status == 'cancelled';
  Duration get timeLeft =>
      createdAt.add(cancelWindow).difference(DateTime.now());
  bool get canCancel => !isCancelled && timeLeft > Duration.zero;

  // ┌──── Firestore ↔ كلاس ────┐
  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'note': note,
        'items': items,
        'discount': discount,
        'total': total,
        'gift': gift,
        'status': status,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory ShopOrder.fromMap(String id, Map<String, dynamic> m) => ShopOrder(
        id: id,
        uid: (m['uid'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        note: (m['note'] ?? '') as String,
        items: [
          for (final i in (m['items'] as List? ?? []))
            Map<String, dynamic>.from(i as Map),
        ],
        discount: (m['discount'] as num? ?? 0).toDouble(),
        total: (m['total'] as num? ?? 0).toDouble(),
        gift: (m['gift'] ?? '') as String,
        status: (m['status'] ?? 'placed') as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (m['createdAt'] as num? ?? 0).toInt()),
      );
}

// ╔══════════════════════════════════════════════╗
// ║   منتجات جاهزة لكل قسم (من صور المشروع)         ║
// ║   • تبان في صفحة القسم لو Firestore فاضي          ║
// ║   • الأدمن يقدر يزيدهم لـ Firebase بضغطة وحدة     ║
// ║     (السعر 0 = "PRICE SOON" لين الأدمن يحطه)     ║
// ╚══════════════════════════════════════════════╝

class ReadyProducts {
  ReadyProducts._();

  static Product _p(String name, int img, String category, String desc) =>
      Product(
        name: name,
        image: ShomoImages.img(img),
        price: 0,
        category: category,
        description: desc,
      );

  static final List<Product> all = [
    // ┌──── أعواد الثقاب (Matches) ────┐
    _p('Match Cloche Trio', 87, 'Matches',
        'Three glass cloches filled with long matches, white and black tips.'),
    _p('Black Tip Cloche', 88, 'Matches',
        'Black-tipped matches in a glass cloche with a striker on the side.'),
    _p('Smoke Glass Cloche', 89, 'Matches',
        'A smoked glass cloche of long matches — a beautiful piece on any table.'),
    _p('Bohème Match Box', 58, 'Matches',
        'Long scented matches in a kraft box, made to light your candle the slow way.'),
    _p('Glass Match Jar', 57, 'Matches',
        'A tall glass jar of long matches with a striker on the side.'),
    _p('Long Matches', 77, 'Matches',
        'Extra-long matches for deep jars and a calm, clean light.'),
    _p('Natural Incense No.02', 90, 'Matches',
        'Hand-rolled incense sticks infused with sandalwood, nutmeg and cinnamon.'),
    _p('Incense Duo', 91, 'Matches',
        'Two boxes of natural incense — a calm ritual for slow evenings.'),
    _p('Incense Collection', 92, 'Matches',
        'Three scents in embossed boxes: vanilla, white sage and palo santo.'),

    // ┌──── الشموع (Candles) ────┐
    _p('Basilicum Candle', 76, 'Candles', 'Green basil and soft woods.'),
    _p('Olive Curve Candle', 21, 'Candles', 'A sculpted jar with a warm glow.'),
    _p('Cocoa Candle', 29, 'Candles', 'Rich cocoa and amber notes.'),
    _p('Pebble Candle', 33, 'Candles', 'Hand-poured in a stone vessel.'),

    // ┌──── المعطّرات (Diffusers) ────┐
    _p('Reed Diffuser', 35, 'Diffusers', 'A soft, lasting scent for any room.'),
    _p('Amber Reed', 51, 'Diffusers', 'Warm amber with black reeds.'),
    _p('Home Diffuser', 52, 'Diffusers', 'A calm scent for your living room.'),
    _p('Clear Diffuser', 54, 'Diffusers', 'Fresh linen in a clear bottle.'),

    // ┌──── الزيوت (Oils) ────┐
    _p('Fragrance Oil', 68, 'Oils', 'A few drops for a room full of scent.'),
    _p('Herbal Oil', 36, 'Oils', 'Dried herbs and green notes.'),
    _p('Amber Oil Set', 38, 'Oils', 'Three amber bottles, three moods.'),
    _p('Green Drop Oil', 81, 'Oils', 'Fresh green fragrance oil.'),
  ];
}
