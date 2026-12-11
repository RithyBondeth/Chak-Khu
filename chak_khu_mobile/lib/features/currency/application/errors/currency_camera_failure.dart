enum CurrencyCameraFailureReason {
  noCamera,
  permissionDenied,
  permissionPreviouslyDenied,
  accessRestricted,
  unavailable,
}

class CurrencyCameraFailure implements Exception {
  const CurrencyCameraFailure(this.reason);

  final CurrencyCameraFailureReason reason;
}
