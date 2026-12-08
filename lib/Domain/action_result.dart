class ActionResult {
  const ActionResult._(this.isSuccess, this.error, this.notices);

  factory ActionResult.success({List<String> notices = const []}) =>
      ActionResult._(true, null, notices);

  factory ActionResult.rejected(String message) =>
      ActionResult._(false, message, const []);

  final bool isSuccess;
  final String? error;
  final List<String> notices;
}