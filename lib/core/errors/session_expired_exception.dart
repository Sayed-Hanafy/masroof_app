
class SessionExpiredException implements Exception {
  final String message;

  SessionExpiredException([
    this.message = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
  ]);

  @override
  String toString() => message;
}
