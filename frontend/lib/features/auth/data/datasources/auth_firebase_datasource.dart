import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lueur/features/auth/data/models/user_model.dart';

typedef FirebaseAuthResult = ({UserModel user, String idToken});

class AuthFirebaseDataSource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  const AuthFirebaseDataSource({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn;

  User? get currentUser => _firebaseAuth.currentUser;

  /// Forces a refresh of the ID token so a session restored from local
  /// storage is checked against Firebase, not a possibly-expired cached token.
  Future<String> refreshIdToken() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw StateError('No signed-in user');
    final token = await user.getIdToken(true);
    if (token == null) throw StateError('Failed to refresh ID token');
    return token;
  }

  Future<FirebaseAuthResult> login({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase login succeeded but returned no user');
    }
    return _toResult(user);
  }

  Future<FirebaseAuthResult> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final createdUser = credential.user;
    if (createdUser == null) {
      throw StateError('Firebase registration succeeded but returned no user');
    }
    await createdUser.updateDisplayName(name);
    await createdUser.reload();
    final refreshedUser = _firebaseAuth.currentUser;
    if (refreshedUser == null) {
      throw StateError('Firebase user disappeared after registration reload');
    }
    return _toResult(refreshedUser, forceTokenRefresh: true);
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  /// Deletes the signed-in Firebase identity from the device. If Firebase
  /// asks for a recent login we just sign out: the account's data is already
  /// gone from the backend.
  Future<void> deleteCurrentUser() async {
    try {
      await _firebaseAuth.currentUser?.delete();
    } on FirebaseAuthException catch (_) {
      // requires-recent-login: nothing else to do from here.
    }
  }

  Future<void> logout() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  Future<FirebaseAuthResult> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw const GoogleSignInCancelledException();

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final googleUserResult = userCredential.user;
    if (googleUserResult == null) {
      throw StateError(
          'Firebase Google sign-in succeeded but returned no user');
    }
    return _toResult(googleUserResult);
  }

  /// [forceTokenRefresh] mints a fresh ID token instead of returning the
  /// cached one — needed right after [register] because the token issued at
  /// account creation predates the `updateDisplayName` call, so its `name`
  /// claim would otherwise be empty when sent to the backend for verification.
  Future<FirebaseAuthResult> _toResult(
    User user, {
    bool forceTokenRefresh = false,
  }) async {
    final idToken = await user.getIdToken(forceTokenRefresh) ?? '';
    return (user: UserModel.fromFirebaseUser(user), idToken: idToken);
  }
}

class GoogleSignInCancelledException implements Exception {
  const GoogleSignInCancelledException();
}
