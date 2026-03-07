import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart' hide Table;
import 'package:local_sales/database/tables.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Sales,
    InventoryExpenses,
    LogisticalExpenses,
    NameIdentifier,
    Business,
  ],
)
class AppDatabase extends _$AppDatabase {
  // After generating code, this class needs to define a `schemaVersion` getter
  // and a constructor telling drift where the database should be stored.
  // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 6;

  // @override
  // MigrationStrategy get migration {
  //   return MigrationStrategy(
  //     onUpgrade: (m, from, to) async {
  //       // Loop through all tables defined in the database and delete them
  //       for (final table in allTables) {
  //         await m.deleteTable(table.actualTableName);
  //       }
  //       // Recreate everything based on the current schema
  //       await m.createAll();
  //     },
  //     beforeOpen: (details) async {
  //       // Optional: Good place to enable foreign keys
  //       await customStatement('PRAGMA foreign_keys = ON');
  //     },
  //   );
  // }

  // Production Migration
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (m, from, to) async {
        // 1. Wrap in a custom statement to ensure foreign keys are handled
        await customStatement('PRAGMA foreign_keys = OFF');
        if (from < 2) {
          // Example: Adding the NameIdentifier table if it didn't exist in v1
          await m.createTable(nameIdentifier);
        }
        if (from < 3) {
          // Example: Adding a new column to an existing table
          // await m.addColumn(sales, sales.newColumnName);
        }
        if (from < 5) {
          // Creating the new tables you just added
          await m.createTable(inventoryExpenses);
          await m.createTable(logisticalExpenses);
          await m.createTable(stock);
        }
        // Re-enable foreign keys after structural changes
        await customStatement('PRAGMA foreign_keys = ON');
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'db_dev_V1',
      native: const DriftNativeOptions(
        // By default, `driftDatabase` from `package:drift_flutter` stores the
        // database files in `getApplicationDocumentsDirectory()`.
        databaseDirectory: getApplicationSupportDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  }
  // Export Logic
  // Inside AppDatabase in database.dart

  // Fetch everything for Export
  Future<List<Category>> getAllCategories() => select(categories).get();
  Future<List<NameIdentifierData>> getAllIdentifiers() =>
      select(nameIdentifier).get();
  Future<List<InventoryExpense>> getAllInventoryExpenses() =>
      select(inventoryExpenses).get();
  Future<List<LogisticalExpense>> getAllLogisticalExpenses() =>
      select(logisticalExpenses).get();
  Future<List<Sale>> getAllSales() => select(sales).get();
  Future<List<StockData>> getAllStock() => select(stock).get();

  Future<List<Sale>> getSalesByRange(DateTime start, DateTime end) =>
      (select(sales)..where((t) => t.date.isBetweenValues(start, end))).get();

  Future<List<InventoryExpense>> getInventoryExpensesByRange(
    DateTime start,
    DateTime end,
  ) => (select(
    inventoryExpenses,
  )..where((t) => t.date.isBetweenValues(start, end))).get();

  Future<List<LogisticalExpense>> getLogisticalExpensesByRange(
    DateTime start,
    DateTime end,
  ) => (select(
    logisticalExpenses,
  )..where((t) => t.date.isBetweenValues(start, end))).get();
  // // // //

  // Import Logic
  // Inside AppDatabase in database.dart

  Future<void> restoreBackup({
    required BusinessCompanion? biz,
    required List<CategoriesCompanion> cats,
    required List<NameIdentifierCompanion> idents,
    required List<StockCompanion> stocks,
    required List<LogisticalExpensesCompanion> logExps,
    required List<InventoryExpensesCompanion> invExps,
    required List<SalesCompanion> saleList,
  }) async {
    // We run this entire process inside a single transaction.
    // If ANY of this fails, the database rolls back to its previous state
    // so the user doesn't lose their data due to a corrupted CSV.
    await transaction(() async {
      // 1. WIPE EXISTING DATA (Reverse order of dependencies)
      await delete(sales).go();
      await delete(inventoryExpenses).go();
      await delete(logisticalExpenses).go();
      await delete(stock).go();
      await delete(nameIdentifier).go();
      await delete(categories).go();
      await delete(business).go();

      // 2. INSERT NEW DATA (Forward order of dependencies)
      if (biz != null) await into(business).insert(biz);

      for (var c in cats) {
        await into(categories).insert(c);
      }
      for (var i in idents) {
        await into(nameIdentifier).insert(i);
      }
      for (var s in stocks) {
        await into(stock).insert(s);
      }
      for (var l in logExps) {
        await into(logisticalExpenses).insert(l);
      }
      for (var e in invExps) {
        await into(inventoryExpenses).insert(e);
      }
      for (var s in saleList) {
        await into(sales).insert(s);
      }
    });
  }
  // // // //

  // Set Up
  Future<int> insertBusiness(BusinessCompanion biz) {
    return into(business).insert(biz);
  }

  // Inside AppDatabase class
  Future<void> updateBusiness(BusinessCompanion entry) => (update(
    business,
  )..where((t) => t.id.equals(entry.id.value))).write(entry);

  // Get the business details (returns null if empty)
  Future<BusinessData?> getBusiness() => select(business).getSingleOrNull();

  // NAME IDENTIFIER && Categories
  Future<int> insertNameIdentifier(NameIdentifierCompanion ni) {
    return into(nameIdentifier).insert(ni);
  }

  Stream<List<NameIdentifierData>> watchIdentifiersByCategory(int categoryId) {
    return (select(
      nameIdentifier,
    )..where((t) => t.category.equals(categoryId))).watch();
  }

  Future<bool> isIdentifierInStock(int identifierId) async {
    final result =
        await (select(stock)
              ..where((t) => t.nameIdentifier.equals(identifierId))
              ..limit(1))
            .get();
    return result.isNotEmpty;
  }

  Future<void> deleteNameIdentifier(int id) {
    return (delete(nameIdentifier)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateNameIdentifier(NameIdentifierCompanion entry) => (update(
    nameIdentifier,
  )..where((t) => t.id.equals(entry.id.value))).write(entry);

  // Safety check: Is the category linked to any items or expenses?
  Future<bool> isCategoryInUse(int categoryId) async {
    final hasItems =
        await (select(nameIdentifier)
              ..where((t) => t.category.equals(categoryId))
              ..limit(1))
            .get();

    final hasLogistics =
        await (select(logisticalExpenses)
              ..where((t) => t.category.equals(categoryId))
              ..limit(1))
            .get();

    return hasItems.isNotEmpty || hasLogistics.isNotEmpty;
  }

  Stream<List<Category>> allCategories() => select(categories).watch();
  Future<int> insertCategory(CategoriesCompanion category) {
    return into(categories).insert(category);
  }

  Future<int> updateCategory(CategoriesCompanion category) {
    return (update(
      categories,
    )..where((tbl) => tbl.id.equals(category.id.value))).write(category);
  }

  Future<int> deleteCategory(int id) {
    return (delete(categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  Stream<List<Category>> watchAllCategories() => select(categories).watch();

  Stream<List<Category>> logisticsCategories() {
    return (select(
          categories,
        )..where((tbl) => tbl.categoryType.equalsValue(CategoryType.logistics)))
        .watch();
  }

  Stream<List<Category>> stockCategories() {
    return (select(categories)
          ..where((tbl) => tbl.categoryType.equalsValue(CategoryType.stock)))
        .watch();
  }

  // END CATEGORIES
  Stream<List<CategoryExpense>> watchLogisticalExpensesByCategory(
    DateTimeRange range,
  ) {
    final amountSum = logisticalExpenses.amount.sum();
    final query = selectOnly(logisticalExpenses).join([
      innerJoin(
        categories,
        categories.id.equalsExp(logisticalExpenses.category),
      ),
    ]);

    query.addColumns([categories.name, amountSum]);
    query.where(
      logisticalExpenses.date.isBetweenValues(range.start, range.end),
    );
    query.groupBy([categories.name]);
    // Order by highest spend first
    query.orderBy([
      OrderingTerm(expression: amountSum, mode: OrderingMode.desc),
    ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => CategoryExpense(
              categoryName: row.read(categories.name) ?? 'Unknown',
              totalAmount: row.read(amountSum) ?? 0,
            ),
          )
          .toList();
    });
  }

  Stream<List<CategoryExpense>> watchInventoryExpensesByCategory(
    DateTimeRange range,
  ) {
    final amountSum = inventoryExpenses.amount.sum();
    // For inventory, we join through NameIdentifier to get the Category
    final query = selectOnly(inventoryExpenses).join([
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(inventoryExpenses.nameIdentifier),
      ),
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.addColumns([categories.name, amountSum]);
    query.where(inventoryExpenses.date.isBetweenValues(range.start, range.end));
    query.groupBy([categories.name]);
    query.orderBy([
      OrderingTerm(expression: amountSum, mode: OrderingMode.desc),
    ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => CategoryExpense(
              categoryName: row.read(categories.name) ?? 'Unknown',
              totalAmount: row.read(amountSum) ?? 0,
            ),
          )
          .toList();
    });
  }

  // LOGISTICAL EXPENSES
  Future<int> insertLogisticalExpense(LogisticalExpensesCompanion le) {
    return into(logisticalExpenses).insert(le);
  }

  Future<int> updateLogisticalExpense(LogisticalExpensesCompanion le) {
    return (update(
      logisticalExpenses,
    )..where((tbl) => tbl.id.equals(le.id.value))).write(le);
  }

  Future updateLogisticalExpenseAlt(LogisticalExpensesCompanion entry) {
    return update(logisticalExpenses).replace(entry);
  }

  // Inside your AppDatabase class
  Future<void> deleteInventoryExpenseWithStockCheck(
    InventoryExpense item,
  ) async {
    return transaction(() async {
      // 1. Get current stock for this specific item
      final stock = await getStockIdbyNameIdentifier(item.nameIdentifier);

      if (stock == null) {
        throw Exception("Stock record not found for this item.");
      }

      // 2. Check if removing this purchase would result in negative stock
      // (i.e., Have you already sold these items?)
      if (stock.quantity - item.quantity < 0) {
        throw Exception(
          "Cannot delete: You have ${stock.quantity} in stock, but this record "
          "represents ${item.quantity} units. Delete associated sales first.",
        );
      }

      // 3. Deduct the quantity from the stock table
      await updateStock(
        StockCompanion(
          id: Value(stock.id),
          quantity: Value(stock.quantity - item.quantity),
        ),
      );

      // 4. Delete the inventory expense record
      await (delete(
        inventoryExpenses,
      )..where((t) => t.id.equals(item.id))).go();
    });
  }

  Future deleteLogisticalExpense(int id) {
    return (delete(logisticalExpenses)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<LogisticalExpense> getLogisticalExpenseById(int id) {
    return (select(
      logisticalExpenses,
    )..where((tbl) => tbl.id.equals(id))).getSingle();
  }

  Stream<List<TypedResult>> watchLogExpWithCategory() {
    final query = select(logisticalExpenses).join([
      innerJoin(
        categories,
        categories.id.equalsExp(logisticalExpenses.category),
      ),
    ]);

    // Sort by date descending (newest first)
    query.orderBy([
      OrderingTerm(
        expression: logisticalExpenses.date,
        mode: OrderingMode.desc,
      ),
    ]);

    return query.watch();
  }

  Stream<List<LogisticalExpense>> allLogisticalExpenses() {
    return select(logisticalExpenses).watch();
  }

  Stream<List<LogisticalExpense>> logExpByCategory(int id) {
    return (select(
      logisticalExpenses,
    )..where((tbl) => tbl.category.equals(id))).watch();
  }

  Stream<List<LogisticalExpense>> logExpByDateRange(
    DateTime start,
    DateTime end,
  ) {
    return (select(
      logisticalExpenses,
    )..where((tbl) => tbl.date.isBetweenValues(start, end))).watch();
  }
  // END LOGISTICAL EXPENSES

  // INVENTORY EXPENSES
  Future<int> insertInventoryExpense(InventoryExpensesCompanion ie) {
    return into(inventoryExpenses).insert(ie);
  }

  Future<int> updateInventoryExpense(InventoryExpensesCompanion ie) {
    return (update(
      inventoryExpenses,
    )..where((tbl) => tbl.id.equals(ie.id.value))).write(ie);
  }

  Future deleteInventoryExpense(int id) {
    return (delete(inventoryExpenses)..where((tbl) => tbl.id.equals(id))).go();
  }

  Stream<List<InventoryExpense>> allInventoryExpenses() {
    return select(inventoryExpenses).watch();
  }

  Stream<List<InventoryExpense>> invExpByCategory(int id) {
    return (select(
      inventoryExpenses,
    )..where((tbl) => tbl.nameIdentifier.equals(id))).watch();
  }

  Stream<List<InventoryExpense>> invExpByDateRange(
    DateTime start,
    DateTime end,
  ) {
    return (select(
      inventoryExpenses,
    )..where((tbl) => tbl.date.isBetweenValues(start, end))).watch();
  }

  Future<TypedResult> getInventoryWithCategoryAndName(int id) {
    final query = select(inventoryExpenses).join([
      // FIX: Join inventoryExpenses to NameIdentifier
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(inventoryExpenses.nameIdentifier),
      ),
      // Join NameIdentifier to Categories (This part was correct)
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.where(inventoryExpenses.id.equals(id));
    return query.getSingle();
  }
  // END INVENTORY EXPENSES

  // STOCK
  Future<StockData> getStockById(int id) {
    return (select(stock)..where((tbl) => tbl.id.equals(id))).getSingle();
  }

  Future<int> insertStock(StockCompanion st) {
    return into(stock).insert(st);
  }

  Future<int> updateStock(StockCompanion st) {
    return (update(
      stock,
    )..where((tbl) => tbl.id.equals(st.id.value))).write(st);
  }

  Future deleteStock(int id) {
    return (delete(stock)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<StockData?> getStockIdbyNameIdentifier(int nameId) async {
    return (select(
      stock,
    )..where((tbl) => tbl.nameIdentifier.equals(nameId))).getSingleOrNull();
  }

  Stream<List<StockData>> allStock() {
    return select(stock).watch();
  }

  Stream<List<StockData>> stockByCategory(int id) {
    return (select(
      stock,
    )..where((tbl) => tbl.nameIdentifier.equals(id))).watch();
  }

  Stream<List<TypedResult>> watchStockWithCategoryAndName() {
    final query = select(stock).join([
      // Join 1: Stock to NameIdentifier
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      // Join 2: NameIdentifier to Categories
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    return query.watch();
  }

  Future<TypedResult> getStockWithCategoryAndName(int id) {
    final query = select(stock).join([
      // Join 1: Stock to NameIdentifier
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      // Join 2: NameIdentifier to Categories
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.where(stock.id.equals(id));

    return query.getSingle();
  }
  // END STOCK

  // SALES

  Future<Sale> getSaleById(int id) {
    return (select(sales)..where((tbl) => tbl.id.equals(id))).getSingle();
  }

  Future<TypedResult> getSaleWithIds(int id) {
    final query = select(sales).join([
      // Join Sales to Stock to get the item reference
      innerJoin(stock, stock.id.equalsExp(sales.refStock)),
      // Join Stock to NameIdentifier to get the Identifier ID and Category ID
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
    ]);

    query.where(sales.id.equals(id));

    return query.getSingle();
  }

  Future<List<Sale>> getSalesBystockId(int id) {
    return (select(sales)..where((tbl) => tbl.refStock.equals(id))).get();
  }

  Future<int> insertSale(SalesCompanion sale) {
    return into(sales).insert(sale);
  }

  Future<int> updateSale(SalesCompanion sale) {
    return (update(
      sales,
    )..where((tbl) => tbl.id.equals(sale.id.value))).write(sale);
  }

  Future deleteSale(int id) {
    return (delete(sales)..where((tbl) => tbl.id.equals(id))).go();
  }

  // Fetches all sales ordered by the most recent
  Stream<List<Sale>> allSales() {
    return (select(sales)..orderBy([
          (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<Sale>> saleByDate(DateTime date) {
    return (select(sales)..where((tbl) => tbl.date.equals(date))).watch();
  }

  Stream<List<Sale>> saleByDateRange(DateTime start, DateTime end) {
    return (select(
      sales,
    )..where((tbl) => tbl.date.isBetweenValues(start, end))).watch();
  }

  // Stream<List<Sale>> saleBynameId(int ieNameId) {
  //   return (select(
  //     sales,
  //   )..where((tbl) => tbl.refStock.equals(ieNameId))).watch();
  // }

  // Stream<List<Sale>> saleByCategory(int id) {
  //   return (select(sales)..where((tbl) => tbl.refStock.equals(id))).watch();
  // }

  // Stream<List<Sale>>? watchFilteredSales({int? categoryId, int? identifierId}) {
  //   }
  // END SALES

  // Statistics
  // Helper to sum amount for any table that has 'amount' and 'date' columns
  Stream<int> _watchSum(
    TableInfo table,
    Expression<DateTime> dateColumn,
    String period,
  ) {
    final range = _getRange(period);
    final amountCol = table.columnsByName['amount'] as Expression<int>;
    final sumQuery = amountCol.sum();

    return (selectOnly(table)
          ..addColumns([sumQuery])
          ..where(dateColumn.isBetweenValues(range.start, range.end)))
        // .watchSingle() turns the query into a Stream<int?>
        .watchSingle()
        // we use .map to ensure it returns 0 instead of null
        .map((row) => row.read(sumQuery) ?? 0);
  }

  DateTimeRange _getRange(String period) {
    final now = DateTime.now();
    // Normalize today to 00:00:00.000
    final todayMidnight = DateTime(now.year, now.month, now.day);

    switch (period) {
      case 'today':
        // From 00:00:00 today until 00:00:00 tomorrow
        return DateTimeRange(
          start: todayMidnight,
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'yesterday':
        // From 00:00:00 yesterday until 00:00:00 today
        final yesterday = todayMidnight.subtract(const Duration(days: 1));
        return DateTimeRange(start: yesterday, end: todayMidnight);
      case 'thisMonth':
        // From the 1st of this month until right now (or start of tomorrow)
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'lastMonth':
        // From the 1st of last month until the 1st of this month
        return DateTimeRange(
          start: DateTime(now.year, now.month - 1, 1),
          end: DateTime(now.year, now.month, 1),
        );
      default:
        return DateTimeRange(
          start: todayMidnight,
          end: todayMidnight.add(const Duration(days: 1)),
        );
    }
  }

  // SALES STATS
  Stream<int> watchTotalSalesToday() => _watchSum(sales, sales.date, 'today');
  Stream<int> watchTotalSalesYesterday() =>
      _watchSum(sales, sales.date, 'yesterday');
  Stream<int> watchTotalSalesThisMonth() =>
      _watchSum(sales, sales.date, 'thisMonth');
  Stream<int> watchTotalSalesLastMonth() =>
      _watchSum(sales, sales.date, 'lastMonth');

  Stream<int> watchTotalSalesCustom(DateTime start, DateTime end) {
    final amount = sales.amount.sum();
    return (selectOnly(sales)
          ..addColumns([amount])
          ..where(sales.date.isBetweenValues(start, end)))
        .map((row) => row.read(amount) ?? 0)
        .watchSingle();
  }

  Future<int> totalSales() async {
    final amount = sales.amount.sum();
    final row = await (selectOnly(sales)..addColumns([amount])).getSingle();
    return row.read(amount) ?? 0;
  }

  Stream<List<TypedResult>> watchRecentSalesWithNames() {
    final query = select(sales).join([
      innerJoin(stock, stock.id.equalsExp(sales.refStock)),
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      // Join Categories to NameIdentifier
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.orderBy([OrderingTerm.desc(sales.date)]);
    query.limit(10);

    return query.watch();
  }

  Stream<List<TypedResult>> watchSalesWithNamesFull() {
    final query = select(sales).join([
      innerJoin(stock, stock.id.equalsExp(sales.refStock)),
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      // Join Categories to NameIdentifier
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.orderBy([OrderingTerm.desc(sales.date)]);
    // query.limit(10);

    return query.watch();
  }

  Stream<List<TypedResult>> watchSaleWithNamesFull(int saleId) {
    final query = select(sales).join([
      innerJoin(stock, stock.id.equalsExp(sales.refStock)),
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      // Join Categories to NameIdentifier
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.orderBy([OrderingTerm.desc(sales.date)]);
    // query.limit(10);

    return query.watch();
  }

  // END SALES STATS

  // INVENTORY EXPENSES STATS
  Stream<int> watchTotalInvExpToday() =>
      _watchSum(inventoryExpenses, inventoryExpenses.date, 'today');
  Stream<int> watchTotalInvExpYesterday() =>
      _watchSum(inventoryExpenses, inventoryExpenses.date, 'yesterday');
  Stream<int> watchTotalInvExpThisMonth() =>
      _watchSum(inventoryExpenses, inventoryExpenses.date, 'thisMonth');
  Stream<int> watchTotalInvExpLastMonth() =>
      _watchSum(inventoryExpenses, inventoryExpenses.date, 'lastMonth');

  Stream<int> watchTotalInvExpCustom(DateTime start, DateTime end) {
    final amount = inventoryExpenses.amount.sum();
    return (selectOnly(inventoryExpenses)
          ..addColumns([amount])
          ..where(inventoryExpenses.date.isBetweenValues(start, end)))
        .map((row) => row.read(amount) ?? 0)
        .watchSingle();
  }

  Future<int> totalInvExp() async {
    final amount = inventoryExpenses.amount.sum();
    final row = await (selectOnly(
      inventoryExpenses,
    )..addColumns([amount])).getSingle();
    return row.read(amount) ?? 0;
  }

  // END INVENTORY EXPENSES STATS
  // Fetch recent Inventory Expenses with Names and Categories
  Stream<List<TypedResult>> watchRecentInventoryWithNames() {
    return (select(inventoryExpenses).join([
            innerJoin(
              nameIdentifier,
              nameIdentifier.id.equalsExp(inventoryExpenses.nameIdentifier),
            ),
            innerJoin(
              categories,
              categories.id.equalsExp(nameIdentifier.category),
            ),
          ])
          ..orderBy([OrderingTerm.desc(inventoryExpenses.date)])
          ..limit(10))
        .watch();
  }

  Stream<List<TypedResult>> watchInventoryWithNames() {
    return (select(inventoryExpenses).join([
            innerJoin(
              nameIdentifier,
              nameIdentifier.id.equalsExp(inventoryExpenses.nameIdentifier),
            ),
            innerJoin(
              categories,
              categories.id.equalsExp(nameIdentifier.category),
            ),
          ])
          ..orderBy([OrderingTerm.desc(inventoryExpenses.date)])
          ..limit(10))
        .watch();
  }

  // Fetch recent Logistical Expenses with Categories
  Stream<List<TypedResult>> watchRecentLogisticsWithNames() {
    return (select(logisticalExpenses).join([
            innerJoin(
              categories,
              categories.id.equalsExp(logisticalExpenses.category),
            ),
          ])
          ..orderBy([OrderingTerm.desc(logisticalExpenses.date)])
          ..limit(10))
        .watch();
  }

  // LOGISTICAL STATS
  Stream<int> watchTotalLogExpToday() =>
      _watchSum(logisticalExpenses, logisticalExpenses.date, 'today');
  Stream<int> watchTotalLogExpYesterday() =>
      _watchSum(logisticalExpenses, logisticalExpenses.date, 'yesterday');
  Stream<int> watchTotalLogExpThisMonth() =>
      _watchSum(logisticalExpenses, logisticalExpenses.date, 'thisMonth');
  Stream<int> watchTotalLogExpLastMonth() =>
      _watchSum(logisticalExpenses, logisticalExpenses.date, 'lastMonth');

  Stream<int> watchTotalLogExpCustom(DateTime start, DateTime end) {
    final amount = logisticalExpenses.amount.sum();
    return (selectOnly(logisticalExpenses)
          ..addColumns([amount])
          ..where(logisticalExpenses.date.isBetweenValues(start, end)))
        .map((row) => row.read(amount) ?? 0)
        .watchSingle();
  }

  Future<int> totalLogExp() async {
    final amount = logisticalExpenses.amount.sum();
    final row = await (selectOnly(
      logisticalExpenses,
    )..addColumns([amount])).getSingle();
    return row.read(amount) ?? 0;
  }

  // END Statistics

  Stream<List<CategorySales>> watchSalesByCategory() {
    final amountSum = sales.amount.sum();

    // We join Sales -> Stock -> NameIdentifier -> Categories
    final query = selectOnly(sales).join([
      innerJoin(stock, stock.id.equalsExp(sales.refStock)),
      innerJoin(
        nameIdentifier,
        nameIdentifier.id.equalsExp(stock.nameIdentifier),
      ),
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.addColumns([categories.name, amountSum]);
    query.groupBy([categories.name]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return CategorySales(
          categoryName: row.read(categories.name) ?? 'Unknown',
          totalAmount: row.read(amountSum) ?? 0,
        );
      }).toList();
    });
  }

  Stream<List<StockHealthData>> watchStockHealth({DateTimeRange? range}) {
    // 1. Total Bought (Absolute)
    final totalBoughtExpr = subqueryExpression<int>(
      selectOnly(inventoryExpenses)
        ..addColumns([inventoryExpenses.quantity.sum()])
        ..where(inventoryExpenses.nameIdentifier.equalsExp(nameIdentifier.id)),
    );

    // 2. Total Sold (Absolute)
    final totalSoldAbsoluteExpr = subqueryExpression<int>(
      selectOnly(sales)
        ..join([innerJoin(stock, stock.id.equalsExp(sales.refStock))])
        ..addColumns([sales.quantity.sum()])
        ..where(stock.nameIdentifier.equalsExp(nameIdentifier.id)),
    );

    // 3. Filtered Sold Quantity (Single Column)
    final soldInPeriodExpr = subqueryExpression<int>(
      selectOnly(sales)
        ..join([innerJoin(stock, stock.id.equalsExp(sales.refStock))])
        ..addColumns([sales.quantity.sum()])
        ..where(stock.nameIdentifier.equalsExp(nameIdentifier.id))
        ..where(
          range != null
              ? sales.date.isBetweenValues(range.start, range.end)
              : const Constant(true),
        ),
    );

    // 4. Filtered Revenue (Single Column)
    final revInPeriodExpr = subqueryExpression<int>(
      selectOnly(sales)
        ..join([innerJoin(stock, stock.id.equalsExp(sales.refStock))])
        ..addColumns([sales.amount.sum()])
        ..where(stock.nameIdentifier.equalsExp(nameIdentifier.id))
        ..where(
          range != null
              ? sales.date.isBetweenValues(range.start, range.end)
              : const Constant(true),
        ),
    );

    // 5. Main Query
    final query = select(nameIdentifier).join([
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
    ]);

    query.addColumns([
      totalBoughtExpr,
      totalSoldAbsoluteExpr,
      soldInPeriodExpr,
      revInPeriodExpr,
    ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final bought = row.read(totalBoughtExpr) ?? 0;
        final soldEver = row.read(totalSoldAbsoluteExpr) ?? 0;
        final soldPeriod = row.read(soldInPeriodExpr) ?? 0;
        final revenuePeriod = row.read(revInPeriodExpr) ?? 0;

        return StockHealthData(
          itemName: row.readTable(nameIdentifier).name,
          category: row.readTable(categories).name,
          remaining: bought - soldEver,
          soldInPeriod: soldPeriod,
          revenueInPeriod: revenuePeriod,
          avgSellingPrice: soldPeriod == 0 ? 0.0 : (revenuePeriod / soldPeriod),
          turnoverRate: bought == 0 ? 0.0 : (soldPeriod / bought),
        );
      }).toList();
    });
  }

  Stream<List<StockHealthData>> watchStockHealthAlt({DateTimeRange? range}) {
    // 1. Total Bought (Lifetime) - Kept for reference if needed, or can be removed
    final totalBoughtExpr = subqueryExpression<int>(
      selectOnly(inventoryExpenses)
        ..addColumns([inventoryExpenses.quantity.sum()])
        ..where(inventoryExpenses.nameIdentifier.equalsExp(nameIdentifier.id)),
    );

    // 2. Filtered Sold Quantity (in Period)
    final soldInPeriodExpr = subqueryExpression<int>(
      selectOnly(sales)
        ..join([innerJoin(stock, stock.id.equalsExp(sales.refStock))])
        ..addColumns([sales.quantity.sum()])
        ..where(stock.nameIdentifier.equalsExp(nameIdentifier.id))
        ..where(
          range != null
              ? sales.date.isBetweenValues(range.start, range.end)
              : const Constant(true),
        ),
    );

    // 3. Filtered Revenue (in Period)
    final revInPeriodExpr = subqueryExpression<int>(
      selectOnly(sales)
        ..join([innerJoin(stock, stock.id.equalsExp(sales.refStock))])
        ..addColumns([sales.amount.sum()])
        ..where(stock.nameIdentifier.equalsExp(nameIdentifier.id))
        ..where(
          range != null
              ? sales.date.isBetweenValues(range.start, range.end)
              : const Constant(true),
        ),
    );

    // 4. Filtered Bought Quantity (in Period) - NEW!
    final boughtInPeriodExpr = subqueryExpression<int>(
      selectOnly(inventoryExpenses)
        ..addColumns([inventoryExpenses.quantity.sum()])
        ..where(inventoryExpenses.nameIdentifier.equalsExp(nameIdentifier.id))
        ..where(
          range != null
              ? inventoryExpenses.date.isBetweenValues(range.start, range.end)
              : const Constant(true),
        ),
    );

    // 5. Main Query
    final query = select(nameIdentifier).join([
      innerJoin(categories, categories.id.equalsExp(nameIdentifier.category)),
      // Left join stock to get the CURRENT quantity on hand
      leftOuterJoin(stock, stock.nameIdentifier.equalsExp(nameIdentifier.id)),
    ]);

    query.addColumns([
      totalBoughtExpr,
      soldInPeriodExpr,
      revInPeriodExpr,
      boughtInPeriodExpr,
      stock.quantity, // Add current stock column
    ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final soldPeriod = row.read(soldInPeriodExpr) ?? 0;
        final revenuePeriod = row.read(revInPeriodExpr) ?? 0;
        final boughtPeriod = row.read(boughtInPeriodExpr) ?? 0;

        // This is the quantity sitting on the shelf RIGHT NOW
        final currentStockQty = row.readTableOrNull(stock)?.quantity ?? 0;

        // Calculate Average Inventory for the period
        // Logic: Start Inventory = End Inventory + Sold - Bought
        // Note: This approximation assumes 'currentStockQty' is the End Inventory.
        // If analyzing a past month, this skew is acceptable for small business velocity checks.

        final endInventory = currentStockQty;
        final startInventory = endInventory + soldPeriod - boughtPeriod;

        // Handle edge case where calculated start is negative due to data gaps
        final safeStartInventory = startInventory < 0 ? 0 : startInventory;

        final averageInventory = (safeStartInventory + endInventory) / 2;

        // Calculate Turnover Rate
        // If average inventory is 0, turnover is technically infinite or undefined (handle as 0)
        double turnoverRate = 0.0;
        if (averageInventory > 0) {
          turnoverRate = soldPeriod / averageInventory;
        }

        return StockHealthData(
          itemName: row.readTable(nameIdentifier).name,
          category: row.readTable(categories).name,
          remaining: currentStockQty, // Use the real live stock count
          soldInPeriod: soldPeriod,
          revenueInPeriod: revenuePeriod,
          avgSellingPrice: soldPeriod == 0 ? 0.0 : (revenuePeriod / soldPeriod),
          turnoverRate: turnoverRate,
        );
      }).toList();
    });
  }
}

class StockHealthData {
  final String itemName;
  final String category;
  final int remaining;
  final int soldInPeriod;
  final int revenueInPeriod;
  final double avgSellingPrice;
  final double turnoverRate;

  StockHealthData({
    required this.itemName,
    required this.category,
    required this.remaining,
    required this.soldInPeriod,
    required this.revenueInPeriod,
    required this.avgSellingPrice,
    required this.turnoverRate,
  });
}

// Data class for the Donut Chart
class CategorySales {
  final String categoryName;
  final int totalAmount;
  CategorySales({required this.categoryName, required this.totalAmount});
}

// Simple data class to hold the result
class DailyProfitability {
  final DateTime date;
  final int income;
  final int cost;
  DailyProfitability({
    required this.date,
    required this.income,
    required this.cost,
  });
}

class CategoryExpense {
  final String categoryName;
  final int totalAmount;
  CategoryExpense({required this.categoryName, required this.totalAmount});
}
