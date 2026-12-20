import 'dart:ui';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import '../classes/users.dart';
import '../firebase/shomo_firebase.dart';
import '../style.dart';
import 'main_page.dart';

// ╔══════════════════════════════════════════════╗
// ║  الدخول + إنشاء حساب
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════════╗
// ║  AuthFormState (abstract) — الأب المشترك          ║
// ║  فيه كل اللي تحتاجه صفحة الدخول وصفحة الحساب:     ║
// ║   • run()          : تحميل + أخطاء Firebase       ║
// ║   • glassField()   : حقل شفاف                     ║
// ║   • passwordField(): حقل سر بزر 👁                ║
// ║   • mainButton()   : الزر الكبير                  ║
// ║   • linkButton()   : رابط تحته خط                 ║
// ║  الأبناء: _SignInPageState و _JoinPageState       ║
// ╚══════════════════════════════════════════════╝

abstract class AuthFormState<T extends StatefulWidget> extends State<T> {
  final auth = ShomoAuth();
  bool loading = false;
  bool hidePass = true;

  // ┌──── تشغيل عملية Firebase: تحميل ← نجاح يدخل التطبيق / فشل رسالة ────┐
  Future<void> run(Future<void> Function() action) async {
    setState(() => loading = true);
    try {
      await action();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil("homepage", (_) => false);
      }
    } on AuthException catch (e) {
      if (mounted) showShomoMessage(context, e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget glassField(TextEditingController c, String hint, IconData icon,
      {bool obscure = false, Widget? suffix}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      style: const TextStyle(color: ShomoColors.cream),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: ShomoColors.cream.withValues(alpha: 0.7)),
        prefixIcon: Icon(icon, color: ShomoColors.cream),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget passwordField(TextEditingController c, String hint) => glassField(
        c,
        hint,
        Icons.lock_outline,
        obscure: hidePass,
        suffix: IconButton(
          icon: Icon(hidePass ? Icons.visibility_off : Icons.visibility,
              color: ShomoColors.cream),
          onPressed: () => setState(() => hidePass = !hidePass),
        ),
      );

  Widget mainButton(String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: ShomoColors.cream,
          shape: const StadiumBorder(),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: ShomoColors.cream))
            : Text(label),
      ),
    );
  }

  Widget linkButton(String text, VoidCallback onTap) => TextButton(
        onPressed: onTap,
        child: Text(text,
            style: TextStyle(
              color: ShomoColors.cream.withValues(alpha: 0.9),
              decoration: TextDecoration.underline,
              decorationColor: ShomoColors.cream.withValues(alpha: 0.6),
            )),
      );

  Widget title(String text, double size) => Text(text,
      style: ShomoFonts.serif(size: size, italic: true, color: ShomoColors.cream));
}

// ╔══════════════════════════════════════════╗
// ║   ابن ١: شاشة الدخول                       ║
// ║   زبون / أدمن + Google + زائر              ║
// ╚══════════════════════════════════════════╝

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends AuthFormState<SignInPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  UserRole _role = UserRole.customer;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role == UserRole.admin;
    return GlassStage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          title('Shomo Glow', 40),
          const SizedBox(height: 4),
          Text('Welcome back',
              style: TextStyle(color: ShomoColors.cream.withValues(alpha: 0.8))),
          const SizedBox(height: 22),
          _roleSwitch(),
          const SizedBox(height: 18),
          glassField(_email, 'Email', Icons.person_outline),
          const SizedBox(height: 14),
          passwordField(_pass, 'Password'),
          const SizedBox(height: 24),
          mainButton(
            isAdmin ? 'Login as Admin' : 'Login',
            ShomoColors.olive.withValues(alpha: 0.85),
            () => run(() => auth.login(
                email: _email.text, password: _pass.text, role: _role)),
          ),
          const SizedBox(height: 12),
          GoogleButton(
              onPressed: loading ? null : () => run(auth.loginWithGoogle)),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed("signup"),
            child: const Text('Create an account',
                style: TextStyle(
                    color: ShomoColors.cream, fontWeight: FontWeight.w600)),
          ),
          linkButton('Continue as guest', () {
            auth.loginAsGuest();
            Navigator.of(context).pushReplacementNamed("homepage");
          }),
        ],
      ),
    );
  }

  // ┌──── زر التبديل زبون / أدمن ────┐
  Widget _roleSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(children: [
        _roleChip('Customer', UserRole.customer),
        _roleChip('Admin', UserRole.admin),
      ]),
    );
  }

  Widget _roleChip(String label, UserRole role) {
    final selected = _role == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? ShomoColors.cream.withValues(alpha: 0.9)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? ShomoColors.olive : ShomoColors.cream,
              )),
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════╗
// ║   ابن ٢: حساب جديد (زبون)                  ║
// ║   يتخزن في Firebase Auth + users/{uid}      ║
// ╚══════════════════════════════════════════╝

class JoinPage extends StatefulWidget {
  const JoinPage({super.key});

  @override
  State<JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends AuthFormState<JoinPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassStage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          title('Create account', 36),
          const SizedBox(height: 22),
          glassField(_name, 'Full name', Icons.badge_outlined),
          const SizedBox(height: 14),
          glassField(_email, 'Email', Icons.mail_outline),
          const SizedBox(height: 14),
          passwordField(_pass, 'Password (6+ characters)'),
          const SizedBox(height: 24),
          mainButton(
            'Sign up',
            ShomoColors.walnut.withValues(alpha: 0.9),
            () => run(() => auth.register(
                name: _name.text, email: _email.text, password: _pass.text)),
          ),
          const SizedBox(height: 8),
          linkButton('I already have an account', () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║  الخلفية: تصميم المشروع نفسه تحت                ║
// ║  وفوقه مربع شفاف فيه صورة الشمعة                ║
// ╚══════════════════════════════════════════════╝
class GlassStage extends StatelessWidget {
  final Widget child;
  const GlassStage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ┌──── ١) الرئيسية تحت (للعرض بس، ما تنضغطش) ────┐
          const IgnorePointer(child: ShomoFrame()),

          // ┌──── ٢) تغميق خفيف باش المربع يبان ────┐
          Container(color: ShomoColors.espresso.withValues(alpha: 0.28)),

          // ┌──── ٣) المربع الشفاف في النص ────┐
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Stack(
                        children: [
                          // ── بلور خفيف للي وراه ──
                          Positioned.fill(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                              child: const SizedBox(),
                            ),
                          ),
                          // ── صورة الشمعة شفافة ──
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.55,
                              child: Image.asset(ShomoImages.loginBg,
                                  fit: BoxFit.cover),
                            ),
                          ),
                          Positioned.fill(
                            child: Container(
                                color: Colors.black.withValues(alpha: 0.18)),
                          ),
                          // ── المحتوى ──
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
                            child: child,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ زر Google (بألوان المشروع) ══════════╗
class GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const GoogleButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: ShomoColors.cream.withValues(alpha: 0.92),
          foregroundColor: ShomoColors.walnut,
          side: BorderSide(color: ShomoColors.walnut.withValues(alpha: 0.35)),
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ShomoColors.walnut, width: 1.2),
              ),
              child: Text(
                'G',
                style: ShomoFonts.serif(
                  size: 16,
                  weight: FontWeight.w700,
                  color: ShomoColors.walnut,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Continue with Google',
              style: ShomoFonts.caps(
                size: 11.5,
                weight: FontWeight.w600,
                color: ShomoColors.walnut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════ رسالة الخطأ (AwesomeDialog بشكل المشروع) ══════════╗
void showShomoMessage(BuildContext context, String message,
    {String title = 'Oops'}) {
  AwesomeDialog(
    context: context,
    dialogType: DialogType.info,
    animType: AnimType.scale,
    headerAnimationLoop: false,
    dialogBackgroundColor: ShomoColors.cream,
    dialogBorderRadius: BorderRadius.circular(24),
    // ── أيقونة شمعة بدل الـ X الأحمر ──
    customHeader: Container(
      width: 76,
      height: 76,
      decoration: const BoxDecoration(
        color: ShomoColors.walnut,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.local_fire_department_outlined,
          color: ShomoColors.cream, size: 38),
    ),
    title: title,
    titleTextStyle: ShomoFonts.serif(
      size: 28,
      italic: true,
      color: ShomoColors.espresso,
    ),
    desc: message,
    descTextStyle: TextStyle(
      fontSize: 14.5,
      height: 1.5,
      color: ShomoColors.espresso.withValues(alpha: 0.8),
    ),
    btnOkText: 'Try again',
    btnOkColor: ShomoColors.walnut,
    buttonsBorderRadius: BorderRadius.circular(30),
    btnOkOnPress: () {},
  ).show();
}
