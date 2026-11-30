import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class GameAuth extends ChangeNotifier {
  bool get acceptedTermsThisAttempt => false;
  bool get configured;
  String? get userId;
  String? get email;
  String? get provider;
  bool get busy;
  String? get error;
  Future<void> signIn(String provider, {required bool acceptedTerms});
  Future<void> signOut();
  Future<void> deleteAccount();
}

class SocialGameAuth extends GameAuth {
  SocialGameAuth(this.client, {this.configurationError}) {
    subscription = client?.auth.onAuthStateChange.listen(
      (_) {
        notifyListeners();
      },
      onError: (_) {
        _error = 'Sign-in could not be completed. Please try again.';
        _busy = false;
        notifyListeners();
      },
    );
  }
  final SupabaseClient? client;
  final String? configurationError;
  StreamSubscription<AuthState>? subscription;
  bool _accepted = false;
  @override
  bool get acceptedTermsThisAttempt => _accepted;
  bool _busy = false;
  String? _error;
  @override
  bool get configured => client != null;
  @override
  String? get userId => client?.auth.currentUser?.id;
  @override
  String? get email => client?.auth.currentUser?.email;
  @override
  String? get provider =>
      client?.auth.currentUser?.appMetadata['provider'] as String?;
  @override
  bool get busy => _busy;
  @override
  String? get error => _error ?? configurationError;
  @override
  Future<void> signIn(String provider, {required bool acceptedTerms}) async {
    if (!acceptedTerms) {
      _error = 'Accept the Terms and read the Privacy Policy first.';
      notifyListeners();
      return;
    }
    if (!configured || _busy) return;
    if (provider != 'google' && provider != 'facebook') {
      _error = 'Use Google or Facebook to sign in.';
      notifyListeners();
      return;
    }
    _accepted = true;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final launched = await client!.auth.signInWithOAuth(
        provider == 'google' ? OAuthProvider.google : OAuthProvider.facebook,
        redirectTo: kIsWeb
            ? const String.fromEnvironment('AUTH_WEB_REDIRECT')
            : 'com.vaibhavsonkusare.puzzle2048://login-callback/',
        scopes: provider == 'google'
            ? 'openid email profile'
            : 'email public_profile',
        authScreenLaunchMode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
      );
      if (!launched) {
        _error = 'The sign-in window could not open. Please try again.';
      }
    } catch (_) {
      _error = 'Sign-in unavailable. Check your connection or try again.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  Future<void> signOut() async {
    if (_busy || client == null) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await client!.auth.signOut(scope: SignOutScope.local);
      _accepted = false;
    } catch (_) {
      _error = 'Could not sign out. Please try again.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  Future<void> deleteAccount() async {
    if (_busy || client == null || userId == null) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await client!.functions.invoke('delete-account');
      if (result.status != 200 ||
          result.data is! Map ||
          result.data['deleted'] != true) {
        throw StateError('Deletion not confirmed');
      }
    } catch (_) {
      _error =
          'Deletion was not confirmed. Sign in again and retry. Your local data has not been erased.';
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }
}

Future<GameAuth> initializeGameAuth() async {
  const url = String.fromEnvironment('SUPABASE_URL'),
      key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (url.isEmpty || key.isEmpty) {
    return SocialGameAuth(
      null,
      configurationError:
          'Google and Facebook sign-in is not configured in this build.',
    );
  }
  try {
    await Supabase.initialize(url: url, publishableKey: key);
    return SocialGameAuth(Supabase.instance.client);
  } catch (_) {
    return SocialGameAuth(
      null,
      configurationError:
          'Sign-in setup could not load. Please try again later.',
    );
  }
}
