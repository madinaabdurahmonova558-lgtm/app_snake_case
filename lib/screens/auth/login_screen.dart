import 'package:app_snake_case/screens/auth/google_auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../widgets/fade_slide.dart';
import 'auth_background.dart';
import 'auth_button.dart';
import 'auth_field.dart';
import 'auth_header.dart';
import 'auth_tabs.dart';
import 'login_extras.dart';
import 'login_parts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final nameC = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final pass2 = TextEditingController();
  final nameF = FocusNode();
  final emailF = FocusNode();
  final passF = FocusNode();
  final pass2F = FocusNode();

  bool register = false;
  bool loading = false;
  bool hide = true;
  bool hide2 = true;
  String? error;
  bool googleInitialized = false;

  /// Возвращает текст ошибки или null, если всё в порядке
  String? _check() {
    if (register && nameC.text.trim().isEmpty) return 'Введи своё имя';
    if (email.text.trim().isEmpty || pass.text.isEmpty) {
      return 'Введи email и пароль';
    }
    if (register && pass.text.length < 6) {
      return 'Пароль должен быть минимум 6 символов';
    }
    if (register && pass.text != pass2.text) return 'Пароли не совпадают';
    return null;
  }

  Future<void> signInWithGoogle() async {
    if (loading) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await GoogleAuthService.signIn();

      // Root сам переключит экран после успешного входа.
    } on FirebaseAuthException catch (ex) {
      if (mounted) {
        setState(() => error = authMessage(ex.code));
      }
    } catch (ex) {
      if (mounted) {
        setState(() {
          error = 'Не удалось войти через Google. Попробуй ещё раз.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> submit() async {
    final problem = _check();
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      if (register) {
        final cred = await auth.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
        try {
          await cred.user?.updateDisplayName(nameC.text.trim());
        } catch (_) {}
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
      }
      // Дальше экран переключит Root сам
    } on FirebaseAuthException catch (ex) {
      if (mounted) setState(() => error = authMessage(ex.code));
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Что-то пошло не так. Попробуй ещё раз');
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> resetPassword() async {
    final e = email.text.trim();
    if (e.isEmpty) {
      setState(() => error = 'Введи email, чтобы сбросить пароль');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: e);
      if (!mounted) return;
      setState(() => error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Письмо для сброса пароля отправлено на $e')),
      );
    } on FirebaseAuthException catch (ex) {
      if (mounted) setState(() => error = authMessage(ex.code));
    }
  }

  @override
  void dispose() {
    for (final t in [nameC, email, pass, pass2]) {
      t.dispose();
    }
    for (final f in [nameF, emailF, passF, pass2F]) {
      f.dispose();
    }
    super.dispose();
  }

  void _setRegister(bool v) => setState(() {
    register = v;
    error = null;
  });

  /// Плавно показывает или прячет блок
  Widget _animated(Widget? child) => AnimatedSize(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
    alignment: Alignment.topCenter,
    child: child ?? const SizedBox(width: double.infinity),
  );

  Widget _switchLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          register ? 'Уже есть аккаунт?' : 'Нет аккаунта?',
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
        ),
        TextButton(
          onPressed: loading ? null : () => _setRegister(!register),
          child: Text(
            register ? 'Войти' : 'Создать',
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _form() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTabs(register: register, onChanged: _setRegister),
        SizedBox(height: 2.5.h),
        AuthTitle(register: register),
        SizedBox(height: 2.2.h),
        _animated(
          register
              ? AuthField(
                  label: 'Имя',
                  ctrl: nameC,
                  icon: Icons.person_rounded,
                  hint: 'Как тебя зовут?',
                  cap: TextCapitalization.words,
                  focus: nameF,
                  onSubmitted: (_) => emailF.requestFocus(),
                )
              : null,
        ),
        AuthField(
          label: 'Email',
          ctrl: email,
          icon: Icons.email_rounded,
          hint: 'name@gmail.com',
          type: TextInputType.emailAddress,
          focus: emailF,
          action: TextInputAction.done,
          autocorrect: false,
        ),
        AuthField(
          label: 'Пароль',
          ctrl: pass,
          icon: Icons.lock_rounded,
          hint: 'Введи пароль',
          obscure: hide,
          focus: passF,
          suffix: EyeButton(
            hidden: hide,
            onTap: () => setState(() => hide = !hide),
          ),
          action: register ? TextInputAction.next : TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => register ? pass2F.requestFocus() : submit(),
        ),
        _animated(
          register
              ? Column(
                  children: [
                    PasswordStrengthBar(password: pass.text),
                    AuthField(
                      label: 'Повтори пароль',
                      ctrl: pass2,
                      icon: Icons.lock_outline_rounded,
                      hint: 'Ещё раз тот же пароль',
                      obscure: hide2,
                      focus: pass2F,
                      suffix: EyeButton(
                        hidden: hide2,
                        onTap: () => setState(() => hide2 = !hide2),
                      ),
                      action: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => submit(),
                    ),
                    PasswordMatchHint(pass: pass.text, pass2: pass2.text),
                  ],
                )
              : null,
        ),
        if (!register)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: loading ? null : resetPassword,
              child: Text('Забыли пароль?', style: TextStyle(fontSize: 13.sp)),
            ),
          ),
        _animated(
          error == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(bottom: 1.5.h),
                  child: ErrorBox(error!),
                ),
        ),
        SizedBox(height: 0.5.h),

        AuthButton(
          label: register ? 'Создать аккаунт' : 'Войти',
          loading: loading,
          onPressed: submit,
        ),

        SizedBox(height: 1.5.h),

        // Разделитель
        Row(
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Text(
                'или',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey.shade300)),
          ],
        ),

        SizedBox(height: 1.5.h),

        // Кнопка Google
        SizedBox(
          width: double.infinity,
          height: 6.h,
          child: OutlinedButton(
            onPressed: loading ? null : signInWithGoogle,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF202124),
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'G',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4285F4),
                  ),
                ),
                SizedBox(width: 3.w),
                Text(
                  'Продолжить с Google',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 1.h),
        Center(child: _switchLink()),
      ],
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(32),
    boxShadow: [
      BoxShadow(
        color: Colors.green.withValues(alpha: 0.12),
        blurRadius: 30,
        offset: const Offset(0, 14),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(6.w, 3.h, 6.w, 4.h),
                children: [
                  const FadeSlide(index: 0, child: AuthHeader()),
                  SizedBox(height: 3.h),
                  FadeSlide(
                    index: 1,
                    child: Container(
                      padding: EdgeInsets.all(5.w),
                      decoration: _cardDecoration,
                      child: _form(),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  const FadeSlide(index: 2, child: AuthFooter()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
