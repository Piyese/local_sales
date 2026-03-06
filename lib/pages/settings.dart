import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/database/tables.dart';
import 'package:local_sales/main.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _nameController = TextEditingController();
  String _currentName = "...";
  int? _businessId;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBusinessName();
  }

  void _loadBusinessName() async {
    final b = await database.getBusiness();
    if (b != null) {
      setState(() {
        _businessId = b.id;
        _currentName = b.name;
        _nameController.text = b.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader("Business Profile"),
                _buildBusinessCard(),
                const SizedBox(height: 24),
                _buildSectionHeader("Data Management"),
                _buildExportOption(
                  icon: Icons.ios_share,
                  title: "Export All Data",
                  subtitle: "Download everything as a CSV file",
                  onTap: () => _isLoading ? null : _handleExportAll(),
                ),
                _buildExportOption(
                  icon: Icons.calendar_month,
                  title: "Export by Metric/Date",
                  subtitle: "Filter by Sales, Expenses, or Date Range",
                  onTap: () => _isLoading ? null : _handleExportByDateRange(),
                ),
                _buildExportOption(
                  icon: Icons.settings_backup_restore,
                  title: "Import / Restore Data",
                  subtitle: "Replace current data with a CSV backup",
                  onTap: () => _isLoading ? null : _handleImportData(),
                ),
              ],
            ),
          ),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildBusinessCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF1CA2A7),
          child: Icon(Icons.store, color: Colors.white),
        ),
        title: Text(
          _currentName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text("Tap to rename your business"),
        trailing: const Icon(Icons.edit_outlined, size: 20),
        onTap: _showRenameDialog,
      ),
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueGrey),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<void> getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    String version = packageInfo.version; // e.g., "1.0.0"
    String buildNumber = packageInfo.buildNumber; // e.g., "1"

    print("App Version: $version+$buildNumber");
  }

  Widget _buildVersionInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            "Duka Yangu",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          // Text(
          //   "PackageInfo.fromPlatform().version,,",
          //   style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          // ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Text(
                  "v${snapshot.data!.version}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // --- Logic Placeholders ---
  void _showRenameDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Rename Business"),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Enter new name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = _nameController.text.trim();
              if (newName.isNotEmpty && _businessId != null) {
                // 1. Update Database
                await database.updateBusiness(
                  BusinessCompanion(
                    id: Value(_businessId!),
                    name: Value(newName),
                  ),
                );

                // 2. Update Local UI State
                setState(() {
                  _currentName = newName;
                });

                if (ctx.mounted) Navigator.pop(ctx);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Business name updated!")),
                  );
                }
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _handleExportAll() async {
    setState(() => _isLoading = true);

    try {
      final biz = await database.getBusiness();
      final cats = await database.getAllCategories();
      final idents = await database.getAllIdentifiers();
      final invExps = await database.getAllInventoryExpenses();
      final logExps = await database.getAllLogisticalExpenses(); // Added
      final sales = await database.getAllSales();
      final stock = await database.getAllStock(); // Added

      List<List<dynamic>> rows = [];

      // --- BUSINESS PROFILE ---
      rows.add(["--- BUSINESS PROFILE ---"]);
      rows.add(["ID", "Name"]);
      rows.add([biz?.id, biz?.name]);
      rows.add([]);

      // --- CATEGORIES ---
      rows.add(["--- CATEGORIES ---"]);
      rows.add(["ID", "Name", "Type"]);
      for (var c in cats) {
        rows.add([c.id, c.name, c.categoryType.name]);
      }
      rows.add([]);

      // --- ITEM IDENTIFIERS ---
      rows.add(["--- ITEM IDENTIFIERS ---"]);
      rows.add(["ID", "Category_ID", "Name"]);
      for (var i in idents) {
        rows.add([i.id, i.category, i.name]);
      }
      rows.add([]);

      // --- LOGISTICAL EXPENSES (NEW) ---
      rows.add(["--- LOGISTICAL EXPENSES ---"]);
      rows.add(["ID", "Date", "Category_ID", "Amount", "Note"]);
      for (var l in logExps) {
        rows.add([
          l.id,
          l.date.toIso8601String(),
          l.category,
          l.amount,
          l.note,
        ]);
      }
      rows.add([]);

      // --- INVENTORY PURCHASES ---
      rows.add(["--- INVENTORY PURCHASES ---"]);
      rows.add([
        "ID",
        "Item_ID",
        "Date",
        "Qty",
        "Total_Amount",
        "Avg_Price",
        "Note",
      ]);
      for (var e in invExps) {
        rows.add([
          e.id,
          e.nameIdentifier,
          e.date.toIso8601String(),
          e.quantity,
          e.amount,
          e.avgPrice,
          e.note,
        ]);
      }
      rows.add([]);

      // --- CURRENT STOCK (NEW) ---
      rows.add(["--- CURRENT STOCK ---"]);
      rows.add(["ID", "Item_ID", "Quantity"]);
      for (var s in stock) {
        rows.add([s.id, s.nameIdentifier, s.quantity]);
      }
      rows.add([]);

      // --- SALES ---
      rows.add(["--- SALES ---"]);
      rows.add(["ID", "Date", "Stock_ID", "Qty", "Total_Amount", "Note"]);
      for (var s in sales) {
        rows.add([
          s.id,
          s.date.toIso8601String(),
          s.refStock,
          s.quantity,
          s.amount,
          s.note,
        ]);
      }

      // Convert and Share
      String csvData = const ListToCsvConverter().convert(rows);
      final directory = await getTemporaryDirectory();
      final fileName =
          "Full_Backup_${biz?.name ?? 'Duka'}_${DateTime.now().day}_${DateTime.now().month}.csv";
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvData);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Duka Business Data Backup');
    } catch (e) {
      debugPrint("Export Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Export failed: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleExportByDateRange() async {
    // 1. Ask user for the date range
    final DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1CA2A7), // Match your app theme
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange == null) return; // User cancelled

    setState(() => _isLoading = true);

    try {
      final start = pickedRange.start;
      final end = pickedRange.end.add(
        const Duration(hours: 23, minutes: 59),
      ); // Include the whole end day

      // 2. Fetch filtered data and global metadata
      final biz = await database.getBusiness();
      final cats = await database.getAllCategories();
      final idents = await database.getAllIdentifiers();

      // Filtered transactions
      final sales = await database.getSalesByRange(start, end);
      final invExps = await database.getInventoryExpensesByRange(start, end);
      final logExps = await database.getLogisticalExpensesByRange(start, end);

      List<List<dynamic>> rows = [];

      // Header info
      rows.add(["--- EXPORT BY DATE RANGE ---"]);
      rows.add(["Business", biz?.name ?? "My Duka"]); //
      rows.add(["Period", "${start.toLocal()} to ${end.toLocal()}"]);
      rows.add([]);

      // We include Metadata (Categories/Names) so the IDs make sense to the user
      rows.add(["--- METADATA (Categories & Items) ---"]);
      for (var c in cats) {
        rows.add(["CATEGORY", c.id, c.name, c.categoryType.name]);
      }
      for (var i in idents) {
        rows.add(["ITEM_NAME", i.id, i.category, i.name]);
      }
      rows.add([]);

      // --- FILTERED LOGISTICAL EXPENSES ---
      rows.add(["--- LOGISTICAL EXPENSES ($start to $end) ---"]);
      rows.add(["ID", "Date", "Category_ID", "Amount", "Note"]);
      for (var l in logExps) {
        rows.add([
          l.id,
          l.date.toIso8601String(),
          l.category,
          l.amount,
          l.note,
        ]);
      }
      rows.add([]);

      // --- FILTERED INVENTORY PURCHASES ---
      rows.add(["--- INVENTORY PURCHASES ($start to $end) ---"]);
      rows.add([
        "ID",
        "Item_ID",
        "Date",
        "Qty",
        "Total_Amount",
        "Avg_Price",
        "Note",
      ]);
      for (var e in invExps) {
        rows.add([
          e.id,
          e.nameIdentifier,
          e.date.toIso8601String(),
          e.quantity,
          e.amount,
          e.avgPrice,
          e.note,
        ]);
      }
      rows.add([]);

      // --- FILTERED SALES ---
      rows.add(["--- SALES ($start to $end) ---"]);
      rows.add(["ID", "Date", "Stock_ID", "Qty", "Total_Amount", "Note"]);
      for (var s in sales) {
        rows.add([
          s.id,
          s.date.toIso8601String(),
          s.refStock,
          s.quantity,
          s.amount,
          s.note,
        ]);
      }

      // 3. Convert and Share
      String csvData = const ListToCsvConverter().convert(rows);
      final directory = await getTemporaryDirectory();

      final safeBizName = biz?.name.replaceAll(' ', '_') ?? 'Duka';
      final fileName =
          "${safeBizName}_Filtered_${start.day}_${start.month}_to_${end.day}_${end.month}.csv";
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvData);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Filtered Business Export');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Export failed: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleImportData() async {
    // 1. DANGER WARNING DIALOG
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("⚠️ Restore Backup?"),
        content: const Text(
          "This will ERASE all current app data and replace it with the selected backup file. This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Erase & Restore"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // 2. PICK THE FILE
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result == null || result.files.single.path == null) return;

    setState(() => _isLoading = true);

    try {
      // 3. READ AND PARSE CSV
      final file = File(result.files.single.path!);
      final csvString = await file.readAsString();
      final List<List<dynamic>> rows = const CsvToListConverter().convert(
        csvString,
      );

      // Holders for our parsed data
      BusinessCompanion? newBiz;
      List<CategoriesCompanion> newCats = [];
      List<NameIdentifierCompanion> newIdents = [];
      List<StockCompanion> newStocks = [];
      List<LogisticalExpensesCompanion> newLogExps = [];
      List<InventoryExpensesCompanion> newInvExps = [];
      List<SalesCompanion> newSales = [];

      String currentSection = "";

      // Helper to safely parse IDs whether CSV read them as int or double
      int parseInt(dynamic val) =>
          val is int ? val : (double.tryParse(val.toString())?.toInt() ?? 0);
      double parseDouble(dynamic val) =>
          val is double ? val : (double.tryParse(val.toString()) ?? 0.0);

      // 4. STATE MACHINE TO READ ROWS
      for (var row in rows) {
        if (row.isEmpty) continue;

        final firstCol = row[0].toString();

        // Check if we hit a new section
        if (firstCol.startsWith("--- ")) {
          currentSection = firstCol;
          continue;
        }

        // Skip header rows (they usually start with "ID")
        if (firstCol == "ID" ||
            firstCol == "Period" ||
            firstCol == "Business") {
          continue;
        }

        // Parse based on section
        try {
          if (currentSection == "--- BUSINESS PROFILE ---") {
            newBiz = BusinessCompanion.insert(
              id: Value(parseInt(row[0])),
              name: row[1].toString(),
            );
          } else if (currentSection == "--- CATEGORIES ---") {
            newCats.add(
              CategoriesCompanion.insert(
                id: Value(parseInt(row[0])),
                name: row[1].toString(),
                categoryType: row[2].toString().contains('logistics')
                    ? CategoryType.logistics
                    : CategoryType.stock,
              ),
            );
          } else if (currentSection == "--- ITEM IDENTIFIERS ---") {
            newIdents.add(
              NameIdentifierCompanion.insert(
                id: Value(parseInt(row[0])),
                category: parseInt(row[1]),
                name: row[2].toString(),
              ),
            );
          } else if (currentSection == "--- LOGISTICAL EXPENSES ---") {
            newLogExps.add(
              LogisticalExpensesCompanion.insert(
                id: Value(parseInt(row[0])),
                date: DateTime.parse(row[1].toString()),
                category: parseInt(row[2]),
                amount: parseInt(row[3]),
                note: Value(row[4]?.toString()),
              ),
            );
          } else if (currentSection == "--- INVENTORY PURCHASES ---") {
            newInvExps.add(
              InventoryExpensesCompanion.insert(
                id: Value(parseInt(row[0])),
                nameIdentifier: parseInt(row[1]),
                date: DateTime.parse(row[2].toString()),
                quantity: parseInt(row[3]),
                amount: parseInt(row[4]),
                avgPrice: parseDouble(row[5]),
                note: Value(row[6]?.toString()),
              ),
            );
          } else if (currentSection == "--- CURRENT STOCK ---") {
            newStocks.add(
              StockCompanion.insert(
                id: Value(parseInt(row[0])),
                nameIdentifier: parseInt(row[1]),
                quantity: parseInt(row[2]),
              ),
            );
          } else if (currentSection == "--- SALES ---") {
            newSales.add(
              SalesCompanion.insert(
                id: Value(parseInt(row[0])),
                date: DateTime.parse(row[1].toString()),
                refStock: parseInt(row[2]),
                quantity: parseInt(row[3]),
                amount: parseInt(row[4]),
                note: Value(row[5]?.toString()),
              ),
            );
          }
        } catch (rowError) {
          debugPrint("Error parsing row: $row. Error: $rowError");
          // We skip malformed rows to prevent total failure
        }
      }

      // 5. EXECUTE THE DATABASE RESTORE
      await database.restoreBackup(
        biz: newBiz,
        cats: newCats,
        idents: newIdents,
        stocks: newStocks,
        logExps: newLogExps,
        invExps: newInvExps,
        saleList: newSales,
      );

      // Refresh Local UI
      _loadBusinessName();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Backup restored successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Import Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to restore backup: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
