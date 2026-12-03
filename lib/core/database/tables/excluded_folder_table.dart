import 'package:drift/drift.dart';

@DataClassName('ExcludedFolder')
class ExcludedFoldersTable extends Table {
  TextColumn get path => text()();

  @override
  Set<Column> get primaryKey => {path};
}
