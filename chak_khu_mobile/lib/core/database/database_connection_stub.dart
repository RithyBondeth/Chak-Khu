import 'package:drift/drift.dart';

QueryExecutor openLocalDatabaseConnection() {
  throw UnsupportedError(
    'Local SQLite storage is only supported on native platforms.',
  );
}
