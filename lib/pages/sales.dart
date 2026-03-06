import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';
import 'package:local_sales/pages/new_expense.dart';
import 'package:local_sales/pages/new_sale.dart'; // To access your 'database' instance

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Sales History"),
        centerTitle: false,
      ),
      body: StreamBuilder<List<TypedResult>>(
        stream: database.watchSalesWithNamesFull(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("No sales recorded yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: data.length,
            itemBuilder: (context, index) {
              // Variables
              final row = data[index];
              final id = row.readTable(database.sales).id;
              final amount = row.readTable(database.sales).amount;
              final quantity = row.readTable(database.sales).quantity;
              final date = row.readTable(database.sales).date;
              final category = row.readTable(database.categories).name;
              final name = row.readTable(database.nameIdentifier).name;
              final nameId = row.readTable(database.nameIdentifier).id;

              return _DetailedSaleTile(
                id: id,
                amount: amount,
                quantity: quantity,
                date: date,
                category: category,
                name: name,
                nameId: nameId,
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailedSaleTile extends StatelessWidget {
  final int id;
  final int amount;
  final int quantity;
  final DateTime date;
  final String category;
  final String name;
  final int nameId;

  const _DetailedSaleTile({
    required this.id,
    required this.amount,
    required this.date,
    required this.category,
    required this.name,
    required this.quantity,
    required this.nameId,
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
                Row(
                  children: [
                    Icon(
                      Icons.shopping_cart_checkout,
                      size: 20,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color.fromARGB(255, 76, 76, 76),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amount.toKsh(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "x ${quantity.toString()}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 76, 76, 76),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "${date.day}/${date.month} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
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
                      onPressed: () => _editSale(context),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () =>
                          _deleteSale(context, id, nameId, quantity),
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

  void _editSale(BuildContext context) {
    // Logic for editing
    showTopSheet(context, NewSaleSheet(isEditing: true, saleId: id));
  }

  void _deleteSale(
    BuildContext context,
    int saleId,
    int nameId,
    int quantitySold,
  ) async {
    // 1. Confirm deletion with the user
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Sale?"),
        content: const Text(
          "This will permanently remove the sale record and RESTORE the items to your stock count.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    // 2. Perform the Transaction
    try {
      // find the stock first
      StockData? stock = await database.getStockIdbyNameIdentifier(nameId);

      if (stock == null) {
        throw Exception("Stock not found");
      }

      int stockId = stock.id;
      await database.transaction(() async {
        // A. Get current stock to ensure it still exists
        final stockRow = await (database.select(
          database.stock,
        )..where((tbl) => tbl.id.equals(stockId))).getSingleOrNull();

        if (stockRow != null) {
          // B. Restore the stock quantity
          await database.updateStock(
            StockCompanion(
              id: Value(stockId),
              quantity: Value(stockRow.quantity + quantitySold),
            ),
          );
        }

        // C. Delete the sale record
        await (database.delete(
          database.sales,
        )..where((tbl) => tbl.id.equals(saleId))).go();
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sale deleted and stock restored.")),
        );
      }
    } catch (e) {
      debugPrint("Error deleting sale: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}
