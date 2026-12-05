/// How an export action ended. [ExportCancelled] means the person backed out
/// of a system dialog, which is not an error and shows no message.
sealed class ExportResult {
  const ExportResult();
}

final class ExportCompleted extends ExportResult {
  const ExportCompleted();
}

final class ExportCancelled extends ExportResult {
  const ExportCancelled();
}

final class ExportFailed extends ExportResult {
  const ExportFailed(this.error);

  final Object error;
}
