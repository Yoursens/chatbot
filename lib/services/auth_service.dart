import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Your PHP Admin API URL
  static const String apiUrl = 'http://your-domain.com/admin/api.php';

  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      // Sync to both Cloud Firestore and PHP Admin
      await _saveUserToFirestore(userCredential.user);
      await _syncUserToAdmin(userCredential.user);
      
      return userCredential;
    } catch (e) {
      print('Google Sign-In Error: $e');
      return null;
    }
  }

  Future<UserCredential?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScope.email,
          AppleIDAuthorizationScope.fullName,
        ],
      );

      final OAuthProvider oAuthProvider = OAuthProvider('apple.com');
      final OAuthCredential credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      await _saveUserToFirestore(userCredential.user);
      await _syncUserToAdmin(userCredential.user);
      
      return userCredential;
    } catch (e) {
      print('Apple Sign-In Error: $e');
      return null;
    }
  }

  Future<void> _saveUserToFirestore(User? user) async {
    if (user == null) return;
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': user.displayName ?? 'User',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Log the login event
    await _firestore.collection('logs').add({
      'action': 'User Login',
      'details': 'User ${user.email} logged in via Social Auth',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _syncUserToAdmin(User? user) async {
    if (user == null) return;
    try {
      await http.post(
        Uri.parse(apiUrl),
        body: {
          'action': 'sync_user',
          'firebase_id': user.uid,
          'name': user.displayName ?? 'User',
          'email': user.email ?? '',
          'avatar_url': user.photoURL ?? '',
        },
      );
    } catch (e) {
      print('Failed to sync to Admin: $e');
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
