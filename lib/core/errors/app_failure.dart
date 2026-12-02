enum FailureKind {
  network,
  timeout,
  server,
  validation,
  permission,
  auth,
  unknown,
}

class AppFailure implements Exception {
  final FailureKind kind;
  final String userMessage;

  const AppFailure({
    required this.kind,
    required this.userMessage,
  });

  @override
  String toString() => 'AppFailure($kind: $userMessage)';
}