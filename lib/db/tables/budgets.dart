import 'package:drift/drift.dart';

class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();

  // week / month / year
  TextColumn get type => text()();

  // Budget amount
  RealColumn get amount => real()();

  // Start date (week start / month start / year start)
  DateTimeColumn get startDate => dateTime()();

  // End date (week end / month end / year end)
  DateTimeColumn get endDate => dateTime()();

  // Optional: created timestamp
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
