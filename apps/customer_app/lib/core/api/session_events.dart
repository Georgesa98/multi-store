/// يبلّغ الواجهة أن تجديد الجلسة فشل ويجب إعادة تسجيل الدخول.
class SessionEvents {
  void Function()? onExpired;

  void notifyExpired() => onExpired?.call();
}
