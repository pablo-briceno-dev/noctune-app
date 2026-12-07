import 'package:drift/drift.dart';

/// Archivos de audio que se leyeron pero quedaron bajo la duración mínima.
/// Sirve para no volver a leerlos en cada escaneo, y para recuperarlos si el
/// usuario baja el mínimo
@DataClassName('SkippedFile')
class SkippedFilesTable extends Table {
  TextColumn get path => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  IntColumn get fileModifiedMs => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {path};
}
