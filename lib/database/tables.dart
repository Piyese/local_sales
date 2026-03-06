import 'package:drift/drift.dart';

enum CategoryType { stock, logistics }

class Business extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get categoryType => textEnum<CategoryType>()();
}

class NameIdentifier extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get category =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text()();
}

class LogisticalExpenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get category =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();
}

class InventoryExpenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get nameIdentifier =>
      integer().references(NameIdentifier, #id, onDelete: KeyAction.restrict)();
  DateTimeColumn get date => dateTime()();
  IntColumn get quantity => integer()();
  IntColumn get amount => integer()();
  RealColumn get avgPrice => real()();
  TextColumn get note => text().nullable()();
}

// TODO: add last_modified column
// TODO: add items_sold_so_far column
class Stock extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get nameIdentifier =>
      integer().references(NameIdentifier, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantity => integer()();
}

class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get refStock =>
      integer().references(Stock, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantity => integer()();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();
}
