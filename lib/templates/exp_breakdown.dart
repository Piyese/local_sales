import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart'; // To access global 'database'
import 'package:rxdart/rxdart.dart';

class ExpenseBreakdownWidget extends StatefulWidget {
  const ExpenseBreakdownWidget({super.key});

  @override
  State<ExpenseBreakdownWidget> createState() => _ExpenseBreakdownWidgetState();
}

class _ExpenseBreakdownWidgetState extends State<ExpenseBreakdownWidget> {
  String _selectedPeriod = 'thisMonth';

  DateTimeRange _getRange(String period) {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    switch (period) {
      case 'today':
        return DateTimeRange(
          start: todayMidnight,
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'thisWeek':
        // Start of week (Monday)
        final startOfWeek = todayMidnight.subtract(
          Duration(days: now.weekday - 1),
        );
        return DateTimeRange(
          start: startOfWeek,
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'thisMonth':
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'allTime':
        return DateTimeRange(
          start: DateTime(2000),
          end: DateTime(2100),
        ); // Broad range for SQLite
      default:
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: todayMidnight.add(const Duration(days: 1)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final range = _getRange(_selectedPeriod);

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Time Filters
          _buildPeriodSelector(),
          const Divider(height: 1),

          // 2. Data Streams
          StreamBuilder<List<List<CategoryExpense>>>(
            stream: CombineLatestStream.list([
              database.watchInventoryExpensesByCategory(range),
              database.watchLogisticalExpensesByCategory(range),
            ]),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final invCategories = snapshot.data?[0] ?? [];
              final logCategories = snapshot.data?[1] ?? [];

              // Calculate totals dynamically from the grouped lists
              final totalInv = invCategories.fold(
                0,
                (sum, item) => sum + item.totalAmount,
              );
              final totalLog = logCategories.fold(
                0,
                (sum, item) => sum + item.totalAmount,
              );
              final grandTotal = totalInv + totalLog;

              if (grandTotal == 0) {
                return const Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Center(
                    child: Text(
                      "No expenses for this period.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  // --- PIE CHART SECTION ---
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        SizedBox(
                          height: 100,
                          width: 100,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 35,
                              sections: [
                                PieChartSectionData(
                                  value: totalInv.toDouble(),
                                  color: const Color(0xFF1CA2A7),
                                  title: "",
                                  radius: 12,
                                ),
                                PieChartSectionData(
                                  value: totalLog.toDouble(),
                                  color: Colors.orangeAccent,
                                  title: "",
                                  radius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Total Spent",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                "Ksh $grandTotal",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _legendRow(
                                "Stock",
                                totalInv,
                                const Color(0xFF1CA2A7),
                              ),
                              _legendRow(
                                "Logistics",
                                totalLog,
                                Colors.orangeAccent,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- TABS SECTION FOR TOP CATEGORIES ---
                  DefaultTabController(
                    length: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const TabBar(
                          labelColor: Color(0xFF102A43),
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Color(0xFF1CA2A7),
                          tabs: [
                            Tab(text: "Logistics"),
                            Tab(text: "Stock Purchases"),
                          ],
                        ),
                        // Constrained height for the lists so it doesn't break scroll views
                        SizedBox(
                          height: 250,
                          child: TabBarView(
                            children: [
                              _buildCategoryList(
                                logCategories,
                                totalLog,
                                Colors.orangeAccent,
                              ),
                              _buildCategoryList(
                                invCategories,
                                totalInv,
                                const Color(0xFF1CA2A7),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // --- Helpers ---

  Widget _buildCategoryList(
    List<CategoryExpense> categories,
    int totalAmount,
    Color color,
  ) {
    if (categories.isEmpty) {
      return const Center(
        child: Text("No data.", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: categories.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final percentage = totalAmount > 0
            ? (cat.totalAmount / totalAmount)
            : 0.0;

        return ListTile(
          title: Text(
            cat.categoryName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade100,
            color: color.withValues(alpha: 0.6),
            minHeight: 4,
          ),
          trailing: Text(
            "Ksh ${cat.totalAmount}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        );
      },
    );
  }

  Widget _legendRow(String label, int amount, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const Spacer(),
          Text(
            "Ksh $amount",
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _chip('today', 'Today'),
          _chip('thisWeek', 'This Week'),
          _chip('thisMonth', 'This Month'),
          _chip('allTime', 'All Time'),
        ],
      ),
    );
  }

  Widget _chip(String value, String label) {
    final isSelected = _selectedPeriod == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (s) => setState(() => _selectedPeriod = value),
        selectedColor: Colors.blue.shade50,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: isSelected ? Colors.blue.shade900 : Colors.black87,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
