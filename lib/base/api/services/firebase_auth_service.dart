import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  FirebaseAuthService._();

  // Web OAuth client from google-services.json. The Android plugin requires
  // this server client ID when using the Credential Manager flow.
  static const String _serverClientId =
      '7783958466-j24m4br1dla90ilgi93i6o7m5uoh288p.apps.googleusercontent.com';

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool _googleInitialized = false;

  static Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<bool> emailExistsInAuth(String email) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: '__bitel_account_probe__',
      );
      return true;
    } on FirebaseAuthException catch (error) {
      return error.code == 'wrong-password' ||
          error.code == 'too-many-requests';
    } catch (_) {
      return false;
    }
  }

  static Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<UserCredential?> signInWithGoogle() async {
    if (!_googleInitialized) {
      await _googleSignIn.initialize(serverClientId: _serverClientId);
      _googleInitialized = true;
    }

    final account = await _googleSignIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-google-token',
        message: 'Google did not return an ID token.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  static Future<UserCredential> signInWithApple() {
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    return _auth.signInWithProvider(provider);
  }

  static Future<void> sendEmailSignInLink(String email) {
    return _auth.sendSignInLinkToEmail(
      email: email.trim(),
      actionCodeSettings: ActionCodeSettings(
        url: 'https://bitel-a0a49.firebaseapp.com/email-sign-in',
        handleCodeInApp: true,
        androidPackageName: 'com.bitel.mobile',
        androidInstallApp: true,
        androidMinimumVersion: '1',
        iOSBundleId: 'com.bitel.mobile',
      ),
    );
  }

  static bool isEmailSignInLink(String link) =>
      _auth.isSignInWithEmailLink(link);

  static Future<UserCredential> signInWithEmailLink({
    required String email,
    required String link,
  }) {
    return _auth.signInWithEmailLink(email: email.trim(), emailLink: link);
  }

  static Future<void> signOut() async {
    await _auth.signOut();
    if (_googleInitialized) {
      await _googleSignIn.signOut();
    }
  }
}
