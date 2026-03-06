import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show TypedResult;
import 'package:intl/intl.dart';
import 'package:local_sales/main.dart'; // Add intl to pubspec.yaml for date formatting
import 'package:rxdart/rxdart.dart';

class ActivityTabsCard extends StatelessWidget {
  const ActivityTabsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(15),
                ),
                labelColor: const Color(0xFF102A43),
                unselectedLabelColor: Colors.grey,
                tabs: const [
                  Tab(text: "Recent Transactions"),
                  Tab(text: "Recent Expenses"),
                ],
              ),
            ),
            SizedBox(
              height: 320,
              child: TabBarView(
                children: [_RecentSalesList(), _RecentExpensesList()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSalesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TypedResult>>(
      stream: database.watchRecentSalesWithNames(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        if (data.isEmpty) {
          return const Center(child: Text("No recent sales"));
        }
        // debugPrint

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final row = data[index];
            final amount = row.readTable(database.sales).amount;
            final date = row.readTable(database.sales).date;
            final category = row.readTable(database.categories).name;
            final name = row.readTable(database.nameIdentifier).name;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _buildIcon(Icons.check_circle_outline, Colors.green),
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: Color.fromARGB(255, 43, 95, 101),
                    ),
                  ),
                ],
              ),
              subtitle: Text(DateFormat('jm').format(date)),
              trailing: Text(
                amount.toKsh(),
                style: const TextStyle(
                  color: Color(0xFF2B8A3E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RecentExpensesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<dynamic>>(
      // Combine both streams into one
      stream: Rx.combineLatest2(
        database.watchRecentInventoryWithNames(),
        database.watchRecentLogisticsWithNames(),
        (List<TypedResult> inv, List<TypedResult> log) {
          // Merge and sort by date descending
          final combined = [...inv, ...log];
          combined.sort((a, b) {
            final dateA =
                a.readTableOrNull(database.inventoryExpenses)?.date ??
                a.readTable(database.logisticalExpenses).date;
            final dateB =
                b.readTableOrNull(database.inventoryExpenses)?.date ??
                b.readTable(database.logisticalExpenses).date;
            return dateB.compareTo(dateA);
          });
          return combined.take(10).toList();
        },
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(child: Text("No recent Expenses"));
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(indent: 10, endIndent: 10),
          itemBuilder: (context, index) {
            final row = items[index] as TypedResult;

            // Determine if it's Inventory or Logistical
            final invExp = row.readTableOrNull(database.inventoryExpenses);
            final logExp = row.readTableOrNull(database.logisticalExpenses);
            final category = row.readTable(database.categories);
            // TODO: Category name might bring problems. Solved but lets leave it here judt incase
            final String title = invExp != null
                ? "Stock: ${category.name} - ${row.readTable(database.nameIdentifier).name}"
                : "Logistics: ${category.name}";
            final int amount = invExp?.amount ?? logExp!.amount;
            final DateTime date = invExp?.date ?? logExp!.date;

            return ListTile(
              leading: Icon(
                invExp != null ? Icons.inventory : Icons.local_shipping,
              ),
              title: Text(title),
              subtitle: Text(DateFormat('jm').format(date)),
              trailing: Text(
                amount.toKsh(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          },
        );
      },
    );
  }
}

Widget _buildIcon(IconData icon, Color color) {
  return Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.5),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: color, size: 20),
  );
}
