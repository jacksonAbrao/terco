import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

part 'app_database.g.dart';

@DataClassName('PrayerEventRecord')
class PrayerEvents extends Table {
  TextColumn get id => text()();
  TextColumn get mysteryType => text()();
  IntColumn get decadeIndex => integer()();
  IntColumn get completedAtMs => integer()();
  TextColumn get localDate => text()();
  IntColumn get tzOffsetMinutes => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Uma única linha (id = 1): a sessão em andamento.
@DataClassName('PrayerSessionRecord')
class PrayerSessions extends Table {
  IntColumn get id => integer()();
  TextColumn get mystery => text()();
  IntColumn get stepIndex => integer()();
  TextColumn get startedLocalDate => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSettingRecord')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [PrayerEvents, PrayerSessions, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static Future<AppDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    return AppDatabase(NativeDatabase.createInBackground(File(p.join(dir.path, 'terco.sqlite'))));
  }

  @override
  int get schemaVersion => 1;
}
