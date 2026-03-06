import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';
import 'package:rxdart/rxdart.dart';
import 'package:flutter/material.dart';

enum ProfitPeriod { day, week, month, all }

class SummaryProfitCard extends StatelessWidget {
  SummaryProfitCard({super.key});

  // Notifier to track the selected filter
  final ValueNotifier<ProfitPeriod> _periodNotifier = ValueNotifier(
    ProfitPeriod.all,
  );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProfitPeriod>(
      valueListenable: _periodNotifier,
      builder: (context, selectedPeriod, _) {
        return StreamBuilder<List<dynamic>>(
          stream: CombineLatestStream.list([
            database.allSales(),
            database.allInventoryExpenses(),
            database.allLogisticalExpenses(),
          ]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final now = DateTime.now();

            // Generic filter function based on the selected period
            bool shouldInclude(DateTime date) {
              if (selectedPeriod == ProfitPeriod.all) return true;
              final diff = now.difference(date).inDays;
              if (selectedPeriod == ProfitPeriod.day) return diff < 1;
              if (selectedPeriod == ProfitPeriod.week) return diff < 7;
              if (selectedPeriod == ProfitPeriod.month) return diff < 30;
              return true;
            }

            // Filter data locally in Dart
            final salesData = (snapshot.data![0] as List<Sale>)
                .where((s) => shouldInclude(s.date))
                .toList();
            final invData = (snapshot.data![1] as List<InventoryExpense>)
                .where((e) => shouldInclude(e.date))
                .toList();
            final logData = (snapshot.data![2] as List<LogisticalExpense>)
                .where((e) => shouldInclude(e.date))
                .toList();

            final totalIncome = salesData.fold<int>(
              0,
              (sum, item) => sum + item.amount,
            );
            final totalExpenses =
                invData.fold<int>(0, (sum, item) => sum + item.amount) +
                logData.fold<int>(0, (sum, item) => sum + item.amount);
            final netProfit = totalIncome - totalExpenses;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      // Period Toggle Buttons
                      _buildToggleBar(),
                      const SizedBox(height: 20),
                      const Text(
                        "NET PROFIT",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        netProfit.toKsh(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: netProfit >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const Divider(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _statItem("Income", totalIncome, Colors.blue),
                          _statItem("Expenses", totalExpenses, Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildToggleBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ProfitPeriod.values.map((period) {
          final isSelected = _periodNotifier.value == period;
          return GestureDetector(
            onTap: () => _periodNotifier.value = period,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                        ),
                      ]
                    : [],
              ),
              child: Text(
                period.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.grey,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _statItem(String label, int amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(
          amount.toKsh(),
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
