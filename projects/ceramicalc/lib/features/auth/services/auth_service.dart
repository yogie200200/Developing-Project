// lib/features/auth/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '297400418974-0edlnske8giea5tjjshugf5k96ctc25n.apps.googleusercontent.com',
  );

  // Stream: memantau perubahan status login secara real-time
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Google Sign-In
  Future<User?> signInWithGoogle() async {
    try {
      // Langkah 1: buka popup/bottom sheet pilih akun Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // user cancel

      // Langkah 2: ambil token autentikasi dari Google
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      // Langkah 3: tukar token Google dengan credential Firebase
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Langkah 4: login ke Firebase pakai credential tadi
      final UserCredential userCredential =
      await _auth.signInWithCredential(credential);

      return userCredential.user;
    } catch (e) {
      // Untuk sekarang kita print dulu, nanti bisa diganti error handling proper
      print('Error sign in: $e');
      return null;
    }
  }

  // Sign Out dari Firebase dan Google sekaligus
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}