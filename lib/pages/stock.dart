import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';
import 'package:local_sales/pages/add_stock.dart';
import 'package:local_sales/pages/new_expense.dart';

class StockEntriesPage extends StatelessWidget {
  const StockEntriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Stock Inventory History"),
        centerTitle: false,
      ),
      body: StreamBuilder<List<TypedResult>>(
        // We use the joined stream to get both the expense data and the item name
        stream: database.watchInventoryWithNames(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("No stock entries recorded yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final row = data[index];

              // Extracting table data from the TypedResult
              final entry = row.readTable(database.inventoryExpenses);
              final item = row.readTable(database.nameIdentifier);
              final cat = row.readTable(database.categories);

              return _DetailedStockTile(
                itemData: entry,
                id: entry.id,
                itemName: item.name,
                category: cat.name,
                quantity: entry.quantity,
                amount: entry.amount,
                date: entry.date,
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailedStockTile extends StatelessWidget {
  final int id;
  final String itemName;
  final int quantity;
  final int amount;
  final DateTime date;
  final String category;
  final InventoryExpense itemData;

  const _DetailedStockTile({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.amount,
    required this.date,
    required this.category,
    required this.itemData,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$category - $itemName",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Qty: $quantity items",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Text(
                  amount.toKsh(), // Using your extension from main.dart
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${date.day}/${date.month}/${date.year}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.blue,
                        size: 20,
                      ),
                      onPressed: () => _editEntry(context),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () => _handleDelete(context, itemData),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _editEntry(BuildContext context) {
    // Navigate to your existing add stock sheet in edit mode
    showTopSheet(context, AddStockSheet(isEditing: true, invId: id));
  }

  // Inside your DetailTile or the widget containing it
  void _handleDelete(BuildContext context, InventoryExpense itemData) async {
    // 1. Confirm deletion with the user
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Record?"),
        content: const Text(
          "This will permanently remove this expense and reduce your current stock level.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // 2. Call the database method we created above
      // Assuming 'itemData' is the InventoryExpense record
      await database.deleteInventoryExpenseWithStockCheck(itemData);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Center(child: Text("Entry deleted successfully")),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll("Exception: ", "")),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
