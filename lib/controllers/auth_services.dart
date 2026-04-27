import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AuthServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // FIX: dùng constructor thay vì GoogleSignIn.instance
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // =========================
  // Sign Up Email + Password
  // =========================
  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      Fluttertoast.showToast(msg: 'Sign up successful!');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        Fluttertoast.showToast(msg: 'The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        Fluttertoast.showToast(
          msg: 'The account already exists for that email.',
        );
      } else {
        Fluttertoast.showToast(msg: e.message ?? 'Sign up failed');
      }
      return null;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      return null;
    }
  }

  // =========================
  // Login Email + Password
  // =========================
  Future<User?> login({required String email, required String password}) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      Fluttertoast.showToast(msg: 'Login successful!');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        Fluttertoast.showToast(msg: 'No user found for that email.');
      } else if (e.code == 'wrong-password') {
        Fluttertoast.showToast(msg: 'Wrong password provided.');
      } else {
        Fluttertoast.showToast(msg: e.message ?? 'Login failed');
      }
      return null;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      return null;
    }
  }

  // =========================
  // Google Sign In
  // =========================
  Future<User?> signInWithGoogle() async {
    try {
      // mở popup chọn tài khoản Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        Fluttertoast.showToast(msg: 'Google Sign-In cancelled');
        return null;
      }

      // lấy token
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // login firebase
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      Fluttertoast.showToast(msg: 'Signed in with Google!');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(msg: e.message ?? 'Google login failed');
      return null;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Google Sign-In Error: $e');
      return null;
    }
  }

  // =========================
  // Logout
  // =========================
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();

      Fluttertoast.showToast(msg: 'Signed out successfully');
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error signing out: $e');
    }
  }

  // =========================
  // Current User
  // =========================
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  bool isUserLoggedIn() {
    return _auth.currentUser != null;
  }
}
