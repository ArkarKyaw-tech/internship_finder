import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

class GoogleAuthService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  GoogleAuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  static const String _serverClientId =
      '827590881120-pl7lfonrpelvojfhpfes5jegfmalhu81.apps.googleusercontent.com';

  static const List<String> _driveScopes = [
    'https://www.googleapis.com/auth/drive.file',
  ];

  bool _initialized = false;

  GoogleSignInAccount? _googleUser;
  drive.DriveApi? _driveApi;
  http.Client? _driveHttpClient;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    await _googleSignIn.initialize(serverClientId: _serverClientId);

    _initialized = true;
  }

  /// Google Sign-In + Firebase Authentication.
  Future<UserCredential> signInWithGoogle() async {
    try {
      await _ensureInitialized();

      final googleUser = await _googleSignIn.authenticate();

      _googleUser = googleUser;

      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-google-id-token',
          message: 'Google ID token was not returned.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);

      return await _firebaseAuth.signInWithCredential(credential);
    } catch (error, stackTrace) {
      debugPrint('Google Sign-In error: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  String? _driveAccessToken;

  String? get driveAccessToken => _driveAccessToken;

  /// Request Google Drive permission.
  Future<drive.DriveApi> authorizeDriveAccess() async {
    await _ensureInitialized();

    var googleUser = _googleUser;

    googleUser ??= await _googleSignIn.attemptLightweightAuthentication();

    if (googleUser == null) {
      throw StateError(
        'Google account is unavailable. Please sign in with Google again.',
      );
    }

    _googleUser = googleUser;

    final authorization = await googleUser.authorizationClient.authorizeScopes(
      _driveScopes,
    );

    _driveAccessToken = authorization.accessToken;

    final authClient = GoogleAuthHttpClient(authorization.accessToken);

    _driveHttpClient?.close();

    _driveHttpClient = authClient;
    _driveApi = drive.DriveApi(authClient);

    return _driveApi!;
  }

  drive.DriveApi get driveApi {
    final api = _driveApi;

    if (api == null) {
      throw StateError(
        'Google Drive is not authorized. '
        'Call authorizeDriveAccess() first.',
      );
    }

    return api;
  }

  bool get isDriveAuthorized => _driveApi != null;

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
    } finally {
      _driveHttpClient?.close();
      _driveHttpClient = null;
      _driveAccessToken = null;
      _driveApi = null;
      _googleUser = null;
    }
  }
}

class GoogleAuthHttpClient extends http.BaseClient {
  final String accessToken;
  final http.Client _inner = http.Client();

  GoogleAuthHttpClient(this.accessToken);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $accessToken';
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}
