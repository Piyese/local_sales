import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';

class StockHealthWidget extends StatefulWidget {
  const StockHealthWidget({super.key});

  @override
  State<StockHealthWidget> createState() => _StockHealthWidgetState();
}

class _StockHealthWidgetState extends State<StockHealthWidget> {
  String _selectedPeriod = 'today';

  // Your Range Helper
  DateTimeRange _getRange(String period) {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    switch (period) {
      case 'today':
        return DateTimeRange(
          start: todayMidnight,
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'yesterday':
        return DateTimeRange(
          start: todayMidnight.subtract(const Duration(days: 1)),
          end: todayMidnight,
        );
      case 'thisMonth':
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: todayMidnight.add(const Duration(days: 1)),
        );
      case 'lastMonth':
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      // height: MediaQuery.of(context).size.height * 0.6,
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
          // 1. TOP TOGGLE
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterChip('Today', 'today'),
                const SizedBox(width: 2),
                _filterChip('Yesterday', 'yesterday'),
                const SizedBox(width: 2),
                _filterChip('This Month', 'thisMonth'),
                const SizedBox(width: 2),
                _filterChip('Last Month', 'lastMonth'),
              ],
            ),
          ),

          // 2. DATA LIST
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: StreamBuilder<List<StockHealthData>>(
              stream: database.watchStockHealth(
                range: _getRange(_selectedPeriod),
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final healthData = snapshot.data!;
                if (healthData.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Center(child: Text("No items found.")),
                  );
                }

                return ListView.builder(
                  shrinkWrap:
                      true, // Allows it to sit inside a scrollable Column
                  physics: AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: healthData.length,
                  itemBuilder: (context, index) {
                    final item = healthData[index];
                    return _HealthCard(item: item);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _selectedPeriod == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedPeriod = value);
      },
      selectedColor: Colors.blueGrey.shade100,
      labelStyle: TextStyle(
        fontSize: 12,
        color: isSelected ? Colors.blueGrey.shade900 : Colors.grey,
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  final StockHealthData item;
  const _HealthCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      item.category,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${item.remaining}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const Text(
                      "In Stock",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _metric("Sold", "${item.soldInPeriod}"),
                _metric("Revenue", "Ksh ${item.revenueInPeriod}"),
                _metric(
                  "Avg Price",
                  "Ksh ${item.avgSellingPrice.toStringAsFixed(1)}",
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: item.turnoverRate,
                minHeight: 6,
                backgroundColor: Colors.grey.shade100,
                color: item.turnoverRate > 0.6
                    ? Colors.orange
                    : Colors.blueAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
