import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final previewAccounts = Provider((ref) => PreviewAccounts());

const demoEmail = 'demo@example.com';
const demoPassword = 'SprintX-demo';

String _normalize(String email) => email.trim().toLowerCase();

/// Local UI fixture only. Never issues an identity, token or access to data.
/// Discard the key and all fixtures when the app closes or reloads.
class PreviewAccounts {
  PreviewAccounts() {
    register(demoEmail, demoPassword);
  }

  final _random = Random.secure();
  late final _key = Hmac(
    sha256,
    List.generate(32, (_) => _random.nextInt(256)),
  );
  final _accounts = <String, Digest>{};
  String? rememberedEmail;
  bool _signedIn = false;
  bool get signedIn => _signedIn;
  void signOut() => _signedIn = false;

  Digest _tag(String email, String password) =>
      _key.convert(utf8.encode(jsonEncode([email, password])));

  bool register(String email, String password) {
    final id = _normalize(email);
    if (_accounts.containsKey(id)) return false;
    _accounts[id] = _tag(id, password);
    return true;
  }

  bool signIn(String email, String password, {required bool remember}) {
    final id = _normalize(email);
    if (_accounts[id] != _tag(id, password)) return false;
    _signedIn = true;
    rememberedEmail = remember ? id : null;
    return true;
  }

  PreviewRecovery beginRecovery(String email) =>
      PreviewRecovery._(this, _normalize(email));
}

enum RecoveryStep { code, password, complete }

/// One challenge belongs to one recovery view. Discard it when going back.
class PreviewRecovery {
  PreviewRecovery._(this._accounts, this._email) {
    resend();
  }
  final PreviewAccounts _accounts;
  final String _email;
  var _step = RecoveryStep.code;
  RecoveryStep get step => _step;
  String _code = '';
  String get previewCode => _code;
  late DateTime _expires;
  bool get expired => !DateTime.now().isBefore(_expires);

  String get maskedEmail {
    final parts = _email.split('@');
    return '${parts.first.substring(0, 1)}••••@${parts.last}';
  }

  void resend() {
    if (_step != RecoveryStep.code) return;
    String next;
    do {
      next = _accounts._random.nextInt(10000).toString().padLeft(4, '0');
    } while (next == _code);
    _code = next;
    _expires = DateTime.now().add(const Duration(minutes: 5));
  }

  String? verify(String code) {
    if (_step != RecoveryStep.code || expired) return 'Request a new code.';
    if (code != _code || !_accounts._accounts.containsKey(_email)) {
      return 'Check the code and use a registered demo email.';
    }
    _step = RecoveryStep.password;
    _code = '';
    return null;
  }

  String? reset(String password) {
    if (_step != RecoveryStep.password || expired) {
      return 'Start recovery again.';
    }
    final replacement = _accounts._tag(_email, password);
    if (_accounts._accounts[_email] == replacement) {
      return 'Choose a different password.';
    }
    _accounts._accounts[_email] = replacement;
    _step = RecoveryStep.complete;
    return null;
  }
}
