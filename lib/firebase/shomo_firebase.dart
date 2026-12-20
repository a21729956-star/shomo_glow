import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../classes/products.dart';
import '../classes/users.dart';

// ╔══════════════════════════════════════════════╗
// ║  🔥 كل كود Firebase: الدخول + Google + المنتجات
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════╗
// ║   الجلسة: مين داخل توا للتطبيق          ║
// ╚══════════════════════════════════════╝

class Session {
  Session._();

  static AppUser _currentUser = const Guest();

  static AppUser get currentUser => _currentUser;
}

// ┌──── خطأ برسالة واضحة للمستخدم ────┐
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

// ╔══════════════════════════════════════════╗
// ║   خدمة الدخول — Firebase Auth + Firestore  ║
// ║   كل مستخدم له مستند في: users/{uid}        ║
// ║   فيه: email · name · role                 ║
// ╚══════════════════════════════════════════╝

class ShomoAuth {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _users =
      FirebaseFirestore.instance.collection('users');

  // ┌──── دخول زبون / أدمن ────┐
  Future<AppUser> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const AuthException('Please enter your email and password');
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;

      // ── نجيبو الـ role من Firestore ──
      final doc = await _users.doc(uid).get();
      final AppUser user = doc.exists
          ? AppUser.fromMap(uid, doc.data()!)
          : Customer(uid: uid, email: email.trim());

      // ── اختار Admin بس حسابه مش أدمن؟ نرفضوه ──
      if (role == UserRole.admin && !user.canManageProducts) {
        await _auth.signOut();
        throw const AuthException('This account is not an admin');
      }

      Session._currentUser = user;
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  // ┌──── حساب جديد (ديما زبون) ────┐
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw const AuthException('Please fill in all fields');
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = Customer(
        uid: cred.user!.uid,
        email: email.trim(),
        name: name.trim(),
      );

      // ── نحفظوه في Firestore ──
      await _users.doc(user.uid).set(user.toMap());

      Session._currentUser = user;
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  // ┌──── دخول بحساب Google ────┐
  // ║  ١) نختارو حساب Google                    ║
  // ║  ٢) ناخذو منه credential                   ║
  // ║  ٣) ندخلو بيه لـ Firebase                  ║
  // ║  ٤) أول مرة؟ نسجلوه زبون في users          ║
  Future<AppUser> loginWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw const AuthException('Google sign in was cancelled');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      final fbUser = cred.user!;

      // ── موجود في users؟ لو لا نزيدوه زبون ──
      final doc = await _users.doc(fbUser.uid).get();
      final AppUser user;
      if (doc.exists) {
        user = AppUser.fromMap(fbUser.uid, doc.data()!);
      } else {
        user = Customer(
          uid: fbUser.uid,
          email: fbUser.email ?? googleUser.email,
          name: fbUser.displayName ?? '',
        );
        await _users.doc(user.uid).set(user.toMap());
      }

      Session._currentUser = user;
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    } on AuthException {
      rethrow;
    } on PlatformException catch (e) {
      // ── نوضحو السبب الحقيقي بدل رسالة وحدة لكل شي ──
      debugPrint('Google sign in error: ${e.code} | ${e.message}');
      final text = '${e.code} ${e.message}';
      if (text.contains('ApiException: 10')) {
        throw const AuthException(
            'Google sign in failed (code 10).\nCheck the SHA-1 in Firebase');
      }
      if (e.code == 'network_error' || text.contains('ApiException: 7')) {
        throw const AuthException(
            'No internet connection.\nCheck the phone\'s Wi-Fi or data');
      }
      if (text.contains('12501') || e.code == 'sign_in_canceled') {
        throw const AuthException('Google sign in was cancelled');
      }
      throw AuthException('Google sign in failed:\n${e.code}');
    } catch (e) {
      debugPrint('Google sign in error: $e');
      throw AuthException('Google sign in failed:\n$e');
    }
  }

  // ┌──── المستخدم داخل من قبل؟ نرجعو جلسته ────┐
  Future<void> restoreSession() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return;
    try {
      final doc = await _users.doc(fbUser.uid).get();
      Session._currentUser = doc.exists
          ? AppUser.fromMap(fbUser.uid, doc.data()!)
          : Customer(uid: fbUser.uid, email: fbUser.email ?? '');
    } catch (e) {
      debugPrint('Failed to restore session: $e');
      Session._currentUser =
          Customer(uid: fbUser.uid, email: fbUser.email ?? '');
    }
  }

  // ┌──── دخول كزائر (بلا حساب) ────┐
  AppUser loginAsGuest() {
    Session._currentUser = const Guest();
    return Session._currentUser;
  }

  // ┌──── خروج ────┐
  Future<void> logout() async {
    final wasGuest = !Session._currentUser.canBuy; // ← الزائر سلته تقعد لما يدخل
    await _auth.signOut();
    await GoogleSignIn().signOut(); // ← باش يسألك على الحساب المرة الجاية
    Session._currentUser = const Guest();
    if (wasGuest) return;
    Cart.instance.clear();
    Favorites.instance.clear();
  }

  // ┌──── رسائل الأخطاء بالإنجليزي الواضح ────┐
  static String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Wrong email or password';
      case 'invalid-email':
        return 'This email is not valid';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'network-request-failed':
        return 'No internet connection';
      case 'too-many-requests':
        return 'Too many tries, please wait a moment';
      default:
        return e.message ?? 'Something went wrong';
    }
  }
}

// ╔══════════════════════════════════════════╗
// ║   خدمة المنتجات — Firestore: products       ║
// ║   قراءة (مباشرة) · زيادة · تعديل · مسح       ║
// ╚══════════════════════════════════════════╝

class ProductStore {
  final CollectionReference<Map<String, dynamic>> _products =
      FirebaseFirestore.instance.collection('products');

  // ┌──── ترتيب: order (1 أول) وبعدين الاسم ────┐
  static List<Product> _sorted(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs
        .map((doc) => Product.fromMap(doc.id, doc.data()))
        .toList();
    list.sort((a, b) => a.order != b.order
        ? a.order.compareTo(b.order)
        : a.name.compareTo(b.name));
    return list;
  }

  // ┌──── كل المنتجات، وتتحدث وحدها لما الأدمن يبدّل حاجة ────┐
  Stream<List<Product>> watchAll() => _products.snapshots().map(_sorted);

  // ┌──── منتجات قسم واحد (Candles, Diffusers…) ────┐
  Stream<List<Product>> watchByCategory(String category) {
    return _products
        .where('category', isEqualTo: category)
        .snapshots()
        .map(_sorted);
  }

  // ┌──── زيادة منتج ────┐
  Future<void> add(Product product) => _products.add(product.toMap());

  // ┌──── تعديل منتج ────┐
  Future<void> update(Product product) =>
      _products.doc(product.id).update(product.toMap());

  // ┌──── مسح منتج ────┐
  Future<void> delete(String id) => _products.doc(id).delete();
}

// ╔══════════════════════════════════════════════╗
// ║   الطلبيات (collection 'orders')               ║
// ║   place · watchMine · cancel                     ║
// ╚══════════════════════════════════════════════╝

class OrderStore {
  final CollectionReference<Map<String, dynamic>> _orders =
      FirebaseFirestore.instance.collection('orders');

  // ┌──── طلبية جديدة ────┐
  Future<void> place(ShopOrder order) => _orders.add(order.toMap());

  // ┌──── Firestore ← قائمة مرتبة (الجديدة فوق) ────┐
  static List<ShopOrder> _sorted(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => ShopOrder.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // ┌──── الزبون: طلبياته بس ────┐
  Stream<List<ShopOrder>> watchMine(String uid) =>
      _orders.where('uid', isEqualTo: uid).snapshots().map(_sorted);

  // ┌──── الأدمن: كل الطلبيات ────┐
  Stream<List<ShopOrder>> watchAll() => _orders.snapshots().map(_sorted);

  // ┌──── حسب المستخدم: أدمن ← الكل · زبون ← طلبياته ────┐
  Stream<List<ShopOrder>> watchFor(AppUser user) =>
      user.canManageProducts ? watchAll() : watchMine(user.uid);

  // ┌──── إلغاء (الصفحة تسمح بيه 5 ساعات بس) ────┐
  Future<void> cancel(String id) =>
      _orders.doc(id).update({'status': 'cancelled'});
}
