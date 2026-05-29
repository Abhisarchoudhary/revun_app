import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SocialAuthResult {
  final UserCredential userCredential;
  final String? idToken;
  final String? accessToken;

  SocialAuthResult({
    required this.userCredential,
    this.idToken,
    this.accessToken,
  });
}

class SocialAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _googleServerClientId =
      '27768180970-kitf6saj7op41jp8od1mq28fjqjdtb1s.apps.googleusercontent.com';

  // Google Sign-In
  Future<SocialAuthResult?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn(serverClientId: _googleServerClientId);
      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        Fluttertoast.showToast(msg: "Google sign-in aborted");
        return null;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      return SocialAuthResult(
        userCredential: userCredential,
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
    } on FirebaseAuthException catch (e) {
      _showErrorToast(e.message ?? "Google sign-in failed");
      debugPrint(e.message ?? "Google sign-in failed");
      return null;
    } catch (e) {
      debugPrint("e---${e.toString()}");
      // _showErrorToast(e.toString());
      return null;
    }
  }



  Future<String?> getFCMToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM Token: $fcmToken');
      return fcmToken;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }


  Future<void> requestNotificationPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    } else {
      debugPrint('Notification permission declined');
    }
  }


  // Apple Sign-In
  Future<SocialAuthResult?> signInWithApple() async {
    try {
      final appleProvider = AppleAuthProvider();

      final UserCredential userCredential = kIsWeb
          ? await _auth.signInWithPopup(appleProvider)
          : await _auth.signInWithProvider(appleProvider);

      final idToken = await userCredential.user?.getIdToken();
      return SocialAuthResult(
        userCredential: userCredential,
        idToken: idToken,
      final oauthCred = userCredential.credential;
      return SocialAuthResult(
        userCredential: userCredential,
        idToken: oauthCred is OAuthCredential ? oauthCred.idToken : null,
        accessToken: oauthCred is OAuthCredential ? oauthCred.accessToken : null,
      );
    } on FirebaseAuthException catch (e) {
      _showErrorToast(e.message ?? "Apple sign-in failed");
      return null;
    } catch (e) {
      _showErrorToast(e.toString());
      return null;
    }
  }

  // Facebook Sign-In
  Future<SocialAuthResult?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      print('signInWithFacebook ${result.status}');

      if (result.status == LoginStatus.success) {
        final OAuthCredential credential = FacebookAuthProvider.credential(result.accessToken!.tokenString);
        final userCredential = await _auth.signInWithCredential(credential);
        return SocialAuthResult(
          userCredential: userCredential,
          accessToken: result.accessToken?.tokenString,
        final fbAccessToken = result.accessToken!.tokenString;
        final OAuthCredential credential =
            FacebookAuthProvider.credential(fbAccessToken);
        final userCredential = await _auth.signInWithCredential(credential);
        return SocialAuthResult(
          userCredential: userCredential,
          idToken: null,
          accessToken: fbAccessToken,
        );
      } else if (result.status == LoginStatus.cancelled) {
        _showErrorToast("Facebook sign-in cancelled");
      } else {
        _showErrorToast("Facebook sign-in failed: ${result.message}");
      }
      return null;
    } on FirebaseAuthException catch (e) {
      _showErrorToast(e.message ?? "Facebook sign-in error");
      return null;
    } catch (e) {
      _showErrorToast(e.toString());
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await GoogleSignIn().signOut();
      await FacebookAuth.instance.logOut();
    } catch (e) {
      _showErrorToast("Sign-out failed: ${e.toString()}");
    }
  }

  // Helper for toast
  void _showErrorToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.SNACKBAR,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }
}
