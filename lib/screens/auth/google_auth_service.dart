import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void>? _initialization;

  static Future<UserCredential> signIn() async {
    // Инициализация Google.
    _initialization ??= _googleSignIn.initialize();
    await _initialization;

    // Открываем окно выбора Google-аккаунта.
    final googleUser = await _googleSignIn.authenticate();

    // Получаем токен.
    final googleAuth = googleUser.authentication;

    if (googleAuth.idToken == null) {
      throw FirebaseAuthException(
        code: 'google-id-token-null',
        message: 'Не удалось получить Google ID Token',
      );
    }

    // Создаём Firebase credentials.
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    // Входим или регистрируем пользователя.
    return FirebaseAuth.instance.signInWithCredential(credential);
  }
}
