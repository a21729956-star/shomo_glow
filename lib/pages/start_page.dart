import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../firebase/shomo_firebase.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  صفحة اللوجو
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   شاشة البداية (أول ما يفتح التطبيق)        ║
// ║   البنات (٨٣ بلا خلفية) كبار على أبيض        ║
// ║   بعد ثانيتين ونص:                          ║
// ║   مش داخل ← login · داخل من قبل ← homepage   ║
// ╚══════════════════════════════════════════╝

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  // ┌──── نستنو شوية وبعدها نقررو وين نمشيو ────┐
  Future<void> _start() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    // ── زي الدكتورة: currentUser == null ? login : homepage ──
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    if (loggedIn) await ShomoAuth().restoreSession();

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(loggedIn ? "homepage" : "login");
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white, // ← أبيض زي ما تبي
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── البنات بلا خلفية، كبار (ملصوقين على الأبيض) ──
            Image.asset(
              ShomoImages.aboutCutout,
              width: w * 0.85,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 18),

            // ── الاسم ──
            Text(
              'Shomo Glow',
              style: ShomoFonts.serif(
                size: 44,
                italic: true,
                color: ShomoColors.espresso,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'HAND-POURED CANDLES',
              style: ShomoFonts.caps(size: 10, color: ShomoColors.walnut),
            ),
          ],
        ),
      ),
    );
  }
}
