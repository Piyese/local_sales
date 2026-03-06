import 'package:flutter/material.dart';
import 'package:local_sales/main.dart';
import 'package:local_sales/database/database.dart'; // Your database file

class TotalSales extends StatefulWidget {
  const TotalSales({super.key});

  @override
  State<TotalSales> createState() => _TotalSalesState();
}

class _TotalSalesState extends State<TotalSales> {
  String dropdownValue = "Today";

  // Map dropdown values to the corresponding database streams
  Stream<int> _getSalesStream(AppDatabase db) {
    switch (dropdownValue) {
      case "Yesterday":
        return db.watchTotalSalesYesterday();
      case "This Month":
        return db.watchTotalSalesThisMonth();
      case "Today":
      default:
        return db.watchTotalSalesToday();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _getSalesStream(database),
      builder: (context, snapshot) {
        // Use 0 if data hasn't arrived or table is empty
        final int salesAmount = snapshot.data ?? 0;

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFB4D4EE), Color(0xFFD3F1C1)],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "TOTAL SALES",
                    style: TextStyle(
                      color: Color(0xFF334E68),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                  _buildDropdown(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                salesAmount.toKsh(),
                style: const TextStyle(
                  color: Color(0xFF102A43),
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 20),
              _buildComparisonText(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: dropdownValue,
          items: ["Today", "Yesterday", "This Month"].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (newValue) => setState(() => dropdownValue = newValue!),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildComparisonText() {
    // You can eventually replace this with a real comparison calculation
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Real-time Data",
          style: TextStyle(
            color: Color(0xFF627D98),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.sync, size: 14, color: Color(0xFF2B8A3E)),
            SizedBox(width: 4),
            Text(
              "Updated just now",
              style: TextStyle(
                color: Color(0xFF2B8A3E),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
