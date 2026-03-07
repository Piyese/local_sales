// For first time logins
// Set business details
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/database/tables.dart';
import 'package:local_sales/main.dart'; // To access the global 'database'

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _nameController = TextEditingController();
  bool _isLoading = false;

  void _saveBusiness() async {
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    await database.insertBusiness(
      BusinessCompanion.insert(name: _nameController.text.trim()),
    );

    if (mounted) {
      // Navigate to the Dashboard and remove the onboarding screen from history
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1CA2A7), Color(0xFF5AEFC7)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront, size: 80, color: Colors.white),
            const SizedBox(height: 24),
            const Text(
              "Welcome to Your Duka",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Let's start by naming your business.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "e.g. Kinuthia's General Store",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveBusiness,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Get Started", style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Already have a backup?",
              style: TextStyle(
                color: Color.fromARGB(255, 255, 255, 255),
                fontSize: 14,
              ),
            ),

            TextButton.icon(
              onPressed: () =>
                  _handleImportData(), // We will move the logic here
              icon: const Icon(Icons.upload_file),
              label: const Text("Restore from CSV"),
              style: TextButton.styleFrom(
                foregroundColor: const Color.fromARGB(255, 0, 0, 0),
              ),
            ),
          ],
        ),
      ),
    );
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

      // // Refresh Local UI
      // _loadBusinessName();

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
