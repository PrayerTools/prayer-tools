/// How soon another emailed code may be asked for. The first resend to an
/// address is free; after it, and after each one that follows, there is a
/// [pause]. The server has limits of its own: this keeps people from running
/// into them by tapping.
///
/// Only the last address counts, since a code sent to another one replaces
/// the phone's earlier codes.
class CodeCooldown {
  CodeCooldown({this._now = DateTime.now});

  static const pause = Duration(seconds: 30);

  final DateTime Function() _now;
  String? _email;
  DateTime? _until;

  static String _key(String email) => email.trim().toLowerCase();

  /// A code went to [email].
  void sent(String email) {
    final key = _key(email);
    _until = key == _email ? _now().add(pause) : null;
    _email = key;
  }

  /// How long until [email] may be sent another code; zero when it may now.
  Duration left(String email) {
    final until = _until;
    if (until == null || _key(email) != _email) return Duration.zero;
    final left = until.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  /// The code was used, so the next one is a first one again.
  void clear() => _email = _until = null;
}
