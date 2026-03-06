import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/main.dart';
import 'package:local_sales/pages/new_expense.dart'; // To access your 'database' instance

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Expenses History"),
        centerTitle: false,
      ),
      body: StreamBuilder<List<TypedResult>>(
        stream: database.watchLogExpWithCategory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("No expenses recorded yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: data.length,
            itemBuilder: (context, index) {
              // Variables
              final row = data[index];
              final id = row.readTable(database.logisticalExpenses).id;
              final amount = row.readTable(database.logisticalExpenses).amount;
              final date = row.readTable(database.logisticalExpenses).date;
              final category = row.readTable(database.categories).name;

              return _DetailedExpenseTile(
                id: id,
                amount: amount,
                date: date,
                category: category,
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailedExpenseTile extends StatelessWidget {
  final int id;
  final int amount;
  final DateTime date;
  final String category;

  const _DetailedExpenseTile({
    required this.id,
    required this.amount,
    required this.date,
    required this.category,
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
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  amount.toKsh(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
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
                      onPressed: () => _editExpense(context, id),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () => _deleteExpense(context, id),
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

  void _editExpense(BuildContext context, int id) {
    showTopSheet(context, ExpenseFormSheet(isEditing: true, expenseId: id));
  }

  void _deleteExpense(BuildContext context, int logExpId) async {
    // 1. Confirm deletion with the user
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Expense?"),
        content: const Text("This will permanently remove the expense record."),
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

    await database.deleteLogisticalExpense(logExpId);
  }
}
