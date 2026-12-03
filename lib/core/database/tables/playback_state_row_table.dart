import 'package:drift/drift.dart';

/// Una sola fila (id = 1): qué estaba sonando al cerrar la app.
@DataClassName('PlaybackStateRow')
class PlaybackStatesTable extends Table {
  IntColumn get id => integer()();
  IntColumn get currentIndex => integer().withDefault(const Constant(0))();
  IntColumn get positionMs => integer().withDefault(const Constant(0))();
  BoolColumn get shuffle => boolean().withDefault(const Constant(false))();
  IntColumn get loopMode => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
