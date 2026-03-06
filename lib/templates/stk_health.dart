import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';

class StkkHealthWidget extends StatefulWidget {
  const StkkHealthWidget({super.key});

  @override
  State<StkkHealthWidget> createState() => _StkkHealthWidgetState();
}

class _StkkHealthWidgetState extends State<StkkHealthWidget> {
  String _selectedPeriod =
      'thisMonth'; // Changed default to thisMonth for better context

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
    final range = _getRange(_selectedPeriod);
    // Calculate days in period for velocity text
    final daysInPeriod = range.duration.inDays == 0 ? 1 : range.duration.inDays;

    return Column(
      children: [
        _buildPeriodSelector(),
        Container(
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
          margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: StreamBuilder<List<StockHealthData>>(
            stream: database.watchStockHealth(range: range),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return const Center(child: Text("No data for this period"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  return _buildHealthCard(data[index], daysInPeriod);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHealthCard(StockHealthData item, int daysInPeriod) {
    // NEW LOGIC: Turnover Ratio
    // 1.0 means you sold your average inventory once.
    // We'll use 1.0 as the 'full' mark for the progress bar visually,
    // but the text will show the real number.
    final double visualProgress = item.turnoverRate.clamp(0.0, 1.0);

    // Calculate Days to Sell: How long does it take to sell out current stock level?
    // If turnover is 2.0 in 30 days, it takes 15 days to sell the average stock.
    final String velocityText = item.turnoverRate > 0
        ? "${(daysInPeriod / item.turnoverRate).toStringAsFixed(1)} days to clear"
        : "Not moving";

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      item.category,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: item.remaining < 5
                        ? Colors.red.shade50
                        : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Stock: ${item.remaining}",
                    style: TextStyle(
                      color: item.remaining < 5 ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _metric("Sold", "${item.soldInPeriod}"),
                _metric("Turnover", "${item.turnoverRate.toStringAsFixed(2)}x"),
                _metric("Avg Price", "Ksh ${item.avgSellingPrice.toInt()}"),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Velocity: $velocityText",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "${(item.turnoverRate * 100).toInt()}% Flow",
                  style: TextStyle(
                    fontSize: 11,
                    color: _getHealthColor(item.turnoverRate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: visualProgress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade100,
                // Color logic: High turnover (fast moving) is Green/Blue.
                // Low turnover (stagnant) is Orange/Red.
                color: _getHealthColor(item.turnoverRate),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getHealthColor(double rate) {
    if (rate >= 0.8) return Colors.green;
    if (rate >= 0.4) return Colors.blueAccent;
    if (rate > 0) return Colors.orange;
    return Colors.red.shade300;
  }

  Widget _buildPeriodSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _chip('today', 'Today'),
          _chip('yesterday', 'Yesterday'),
          _chip('thisMonth', 'This Month'),
          _chip('lastMonth', 'Last Month'),
        ],
      ),
    );
  }

  Widget _chip(String value, String label) {
    final isSelected = _selectedPeriod == value;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (s) => setState(() => _selectedPeriod = value),
        selectedColor: Colors.blue.shade100,
        labelStyle: TextStyle(
          color: isSelected ? Colors.blue.shade900 : Colors.black,
          fontSize: 12,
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
