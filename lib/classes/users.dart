// ignore_for_file: prefer_initializing_formals
// ↑ _email private (Encapsulation) ويتعبى من parameter عادي



// ╔══════════════════════════════════════════════╗
// ║  المستخدمين (OOP): AppUser ← Customer / Admin / Guest
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║  المستخدمين — OOP:                         ║
// ║  • Abstraction: AppUser كلاس abstract       ║
// ║  • Inheritance: Customer / Admin / Guest     ║
// ║  • Polymorphism: كل واحد صلاحياته تختلف      ║
// ║  + toMap / fromMap للتخزين في Firestore     ║
// ╚══════════════════════════════════════════╝

enum UserRole { customer, admin, guest }

// ┌──────────── الكلاس الأب (abstract) ────────────┐
abstract class AppUser {
  final String uid; // ← رقم المستخدم في Firebase
  final String _email;
  final String name;

  const AppUser({required this.uid, required String email, this.name = ''})
      : _email = email;

  String get email => _email;

  // ── لازم كل كلاس ابن يعرّفهم ──
  UserRole get role;
  String get displayRole;
  bool get canBuy;

  // ── افتراضياً: ما يقدرش يعدّل المنتجات ──
  bool get canManageProducts => false;

  // ┌──── للتخزين في Firestore (users/{uid}) ────┐
  Map<String, dynamic> toMap() => {
        'email': _email,
        'name': name,
        'role': role.name, // ← 'customer' أو 'admin'
      };

  // ┌──── نبنيه من Firestore حسب الـ role ────┐
  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    final email = (map['email'] ?? '') as String;
    final name = (map['name'] ?? '') as String;
    return (map['role'] == 'admin')
        ? Admin(uid: uid, email: email, name: name)
        : Customer(uid: uid, email: email, name: name);
  }
}

// ┌──────────── الزبون: يتفرج ويشري ────────────┐
class Customer extends AppUser {
  const Customer({required super.uid, required super.email, super.name});

  @override
  UserRole get role => UserRole.customer;

  @override
  String get displayRole => 'Customer';

  @override
  bool get canBuy => true;
}

// ┌──────────── الأدمن: يشري ويعدّل المنتجات ────────────┐
class Admin extends AppUser {
  const Admin({required super.uid, required super.email, super.name});

  @override
  UserRole get role => UserRole.admin;

  @override
  String get displayRole => 'Admin';

  @override
  bool get canBuy => true;

  @override
  bool get canManageProducts => true;
}

// ┌──────────── الزائر: يتفرج بس ────────────┐
class Guest extends AppUser {
  const Guest() : super(uid: '', email: 'guest');

  @override
  UserRole get role => UserRole.guest;

  @override
  String get displayRole => 'Guest';

  @override
  bool get canBuy => false;
}
