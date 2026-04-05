import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/wallet_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final Uuid _uuid = const Uuid();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get current user method (alias for backward compatibility)
  User? getCurrentUser() => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  // Register with email and password
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Create user account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Create user profile in Firestore
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final user = UserModel(
          uid: userId,
          name: name.trim(),
          email: email.trim(),
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(userId).set(user.toMap());

        // Update display name in Firebase Auth
        await userCredential.user!.updateDisplayName(name.trim());

        // Create default Cash wallet
        final defaultWallet = WalletModel(
          id: _uuid.v4(),
          name: 'Cash',
          type: 'cash',
          balance: 0,
          userId: userId,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(userId)
            .collection('wallets')
            .doc(defaultWallet.id)
            .set(defaultWallet.toMap());
      }

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  // Google Sign In
  Future<String?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // User canceled the sign-in
      if (googleUser == null) {
        return null; // Return null instead of error message for user cancellation
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Validate tokens
      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        return 'Failed to get authentication tokens. Please try again.';
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // Check if this is a new user
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        // Create user profile in Firestore for new users
        if (userCredential.user != null) {
          final userId = userCredential.user!.uid;
          final user = UserModel(
            uid: userId,
            name: userCredential.user!.displayName ?? 'User',
            email: userCredential.user!.email ?? '',
            createdAt: DateTime.now(),
          );

          await _firestore.collection('users').doc(userId).set(user.toMap());

          // Create default Cash wallet
          final defaultWallet = WalletModel(
            id: _uuid.v4(),
            name: 'Cash',
            type: 'cash',
            balance: 0,
            userId: userId,
            createdAt: DateTime.now(),
          );

          await _firestore
              .collection('users')
              .doc(userId)
              .collection('wallets')
              .doc(defaultWallet.id)
              .set(defaultWallet.toMap());
        }
      }

      return null; // Success
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors
      if (e.code == 'account-exists-with-different-credential') {
        return 'An account already exists with the same email address.';
      } else if (e.code == 'invalid-credential') {
        return 'Invalid credentials. Please try again.';
      } else if (e.code == 'operation-not-allowed') {
        return 'Google Sign-In is not enabled. Please contact support.';
      } else if (e.code == 'user-disabled') {
        return 'This account has been disabled.';
      }
      return _getErrorMessage(e);
    } on Exception catch (e) {
      // Handle network and other errors
      if (e.toString().contains('network')) {
        return 'Network error. Please check your internet connection.';
      }
      return 'Failed to sign in with Google. Please try again.';
    } catch (e) {
      return 'An unexpected error occurred: ${e.toString()}';
    }
  }

  // Reset password
  Future<String?> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  // Get user-friendly error messages
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'invalid-credential':
        return 'The credentials provided are invalid.';
      default:
        return 'Authentication failed: ${e.message ?? 'Unknown error'}';
    }
  }
}
