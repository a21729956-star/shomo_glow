// ignore_for_file: prefer_const_constructors
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'pages/admin_page.dart';
import 'pages/login_page.dart';
import 'pages/main_page.dart';
import 'pages/start_page.dart';
import 'style.dart';

// ╔══════════════════════════════════════════════╗
// ║        نقطة البداية — Shomo Glow                 ║
// ║                                                  ║
// ║  lib/                                            ║
// ║  ├── classes/   ← الكلاسات (OOP + الوراثة)        ║
// ║  │     users · products · store_items           ║
// ║  ├── firebase/  ← الدخول + المنتجات + الأقسام     ║
// ║  ├── pages/     ← الصفحات                         ║
// ║  ├── parts/     ← قطع الواجهة (نعاود نستعملها)     ║
// ║  └── style.dart ← الألوان + الخطوط + الصور         ║
// ║                                                  ║
// ║  الوراثة في المشروع:                              ║
// ║   AppUser       ← Customer · Admin · Guest       ║
// ║   Product       ← SaleProduct                    ║
// ║   BannerSlide   ← ShopBanner · OfferBanner       ║
// ║   VideoFeature  ← ComingSoonVideo · DeliveryVideo║
// ║   AuthFormState ← SignIn · Join                  ║
// ╚══════════════════════════════════════════════╝

// ╔════ ربط Firebase (نفس طريقة الدكتورة) ════╗
// ║  القيم هذي من ملف:                          ║
// ║  android/app/google-services.json          ║
// ╚══════════════════════════════════════════╝
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: Platform.isAndroid
        ? const FirebaseOptions(
            apiKey: "AIzaSyBexTbRnOxwQmJXJBoigfaBM2qqqDiLoS4", // ← current_key
            appId: "1:577052433092:android:93024c0838704f296dc791", // ← mobilesdk_app_id
            messagingSenderId: "577052433092", // ← project_number
            projectId: "shomo-glow-44145", // ← project_id
          )
        : null, // On iOS or other platforms, use default options
  );

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // ┌──── نراقبو حالة الدخول (تطلع في Debug Console) ────┐
  @override
  void initState() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        debugPrint('User is currently signed out!');
      } else {
        debugPrint('User is signed in!');
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shomo Glow',

      // ── حجم الخط ثابت: ما يتأثرش بتكبير الخط في إعدادات التليفون ──
      // (بدونها التصميم يطلع فيه شريط أصفر Overflow في تليفونات زي Samsung)
      // ┌──── نفس الشكل في كل التليفونات ────┐
      // الخط يصغر شوية في الشاشات الضيقة (المقاس الأساسي: Pixel 4 = 393)
      // وما يكبرش مع إعدادات خط التليفون ← ما فيش أشرطة صفرا
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final scale = (mq.size.width / 393).clamp(0.8, 1.0);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: ShomoColors.olive),
        scaffoldBackgroundColor: ShomoColors.cream,
        textTheme: ShomoFonts.textTheme(ThemeData.light().textTheme),
      ),

      // ── أول صفحة: اللوجو، وهي تقرر login ولا homepage ──
      home: StartPage(),

      // ┌──── الصفحات بأسامي (Named routes) ────┐
      routes: {
        "signup": (context) => JoinPage(),
        "login": (context) => SignInPage(),
        "homepage": (context) => ShomoFrame(),
        "addcategory": (context) => NewCategoryPage(),
      },
    );
  }
}
