import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart'; // To access global 'database'
import 'package:rxdart/rxdart.dart'; // Useful for combining streams

class ExpenseSummaryCard extends StatelessWidget {
  const ExpenseSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<dynamic>>(
      // Combine both expense streams into one
      stream: CombineLatestStream.list([
        database.select(database.inventoryExpenses).watch(),
        database.select(database.logisticalExpenses).watch(),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final invExps = snapshot.data![0] as List<InventoryExpense>;
        final logExps = snapshot.data![1] as List<LogisticalExpense>;

        final totalInv = invExps.fold(0, (sum, item) => sum + item.amount);
        final totalLog = logExps.fold(0, (sum, item) => sum + item.amount);
        final grandTotal = totalInv + totalLog;

        if (grandTotal == 0) return const SizedBox();

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Expense Breakdown",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  // --- PIE CHART ---
                  SizedBox(
                    height: 120,
                    width: 120,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 30,
                        sections: [
                          PieChartSectionData(
                            value: totalInv.toDouble(),
                            color: const Color(0xFF1CA2A7),
                            title: "", // Keep title empty for clean look
                            radius: 15,
                          ),
                          PieChartSectionData(
                            value: totalLog.toDouble(),
                            color: Colors.orangeAccent,
                            title: "",
                            radius: 15,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                  // --- LEGEND & DATA ---
                  Expanded(
                    child: Column(
                      children: [
                        _expenseRow("Stock", totalInv, const Color(0xFF1CA2A7)),
                        const Divider(),
                        _expenseRow("Logistics", totalLog, Colors.orangeAccent),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "Ksh $grandTotal",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _expenseRow(String label, int amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Text(
            "Ksh $amount",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
