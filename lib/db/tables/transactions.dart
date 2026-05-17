import 'package:drift/drift.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  RealColumn get amount => real()();

  TextColumn get type => text()(); // credit / debit

  DateTimeColumn get date => dateTime()();

  TextColumn get sender => text()();

  TextColumn get body => text()();

  TextColumn get txnRef => text().nullable()();

  TextColumn get accountLast4 => text().nullable()();

  TextColumn get category => text().nullable()(); // Step 4

  BoolColumn get isAuto => boolean().withDefault(const Constant(true))();
}
