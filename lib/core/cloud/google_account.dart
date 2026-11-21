import 'package:google_sign_in/google_sign_in.dart';

import 'cloud_store.dart';
import 'drive_store.dart';

/// The Web client ID of the project's Google Cloud setup (STAGE6_PLAN §2.6). Not a secret:
/// it only names the project; Google checks the app's package name and signing key.
const googleServerClientId = '107388886632-lukl8cs9nb2sjj5j14cgnkpvms3j3qtm.apps.googleusercontent.com';

/// The account the dataset is uploaded to.
abstract interface class CloudAccount {
  /// Shows Google's sign-in and permission screens; returns the chosen account's email.
  Future<String> connect();

  /// Forgets the account on this phone. Nothing on the cloud is touched.
  Future<void> disconnect();

  /// An access token for [email]'s Drive permission. May show Google's screens if needed.
  Future<String> token(String email, {bool refresh = false});
}

class GoogleCloudAccount implements CloudAccount {
  static const _scopes = [DriveStore.scope];

  GoogleSignInAccount? _account;
  String? _token;
  Future<void>? _ready;

  GoogleSignIn get _signIn => GoogleSignIn.instance;

  Future<void> _init() => _ready ??= _signIn.initialize(serverClientId: googleServerClientId);

  @override
  Future<String> connect() async {
    await _init();
    try {
      final account = await _signIn.authenticate(scopeHint: _scopes);
      final authorization = await account.authorizationClient.authorizeScopes(_scopes);
      _account = account;
      _token = authorization.accessToken;
      return account.email;
    } on GoogleSignInException catch (e) {
      throw _failed(e);
    }
  }

  @override
  Future<void> disconnect() async {
    await _init();
    await _signIn.signOut();
    _account = null;
    _token = null;
  }

  @override
  Future<String> token(String email, {bool refresh = false}) async {
    await _init();
    try {
      var account = _account;
      if (refresh && _token != null && account != null) {
        await account.authorizationClient.clearAuthorizationToken(accessToken: _token!);
        _token = null;
      }
      if (_token case final token? when account != null && _same(account.email, email)) return token;
      if (account == null || !_same(account.email, email)) {
        account = await _signIn.attemptLightweightAuthentication();
        if (account == null || !_same(account.email, email)) account = await _signIn.authenticate(scopeHint: _scopes);
        if (!_same(account.email, email)) {
          await _signIn.signOut();
          throw CloudSignInNeeded('wrong_account ${account.email}');
        }
        _account = account;
      }
      final client = account.authorizationClient;
      final authorization = await client.authorizationForScopes(_scopes) ?? await client.authorizeScopes(_scopes);
      return _token = authorization.accessToken;
    } on GoogleSignInException catch (e) {
      throw _failed(e);
    }
  }

  static bool _same(String a, String b) => a.trim().toLowerCase() == b.trim().toLowerCase();

  static CloudSignInNeeded _failed(GoogleSignInException e) =>
      CloudSignInNeeded('${e.code.name}${e.description == null ? '' : ': ${e.description}'}');
}
