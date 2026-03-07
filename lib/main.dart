import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/pages/add_stock.dart';
import 'package:local_sales/pages/new_expense.dart';
import 'package:local_sales/pages/new_sale.dart';
import 'package:local_sales/pages/onboard.dart';
// import 'package:local_sales/templates/exp_summary.dart';
// import 'package:local_sales/templates/stockhealth.dart';
import 'package:local_sales/templates/analytic_header.dart';
import 'package:local_sales/templates/categories.dart';
import 'package:local_sales/templates/exp_breakdown.dart';
import 'package:local_sales/templates/header.dart';
import 'package:local_sales/templates/recents.dart';
import 'package:local_sales/templates/stk_health.dart';
import 'package:local_sales/templates/totalsales.dart';
import 'package:local_sales/templates/pnl_summary.dart';

late AppDatabase database;
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  database = AppDatabase();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Local Sales',
      theme: ThemeData(primarySwatch: Colors.blue),
      // Define routes for easy navigation
      routes: {
        '/dashboard': (context) =>
            const MyHomePage(title: "Duka Yangu"), // Your main home/dashboard
        '/onboarding': (context) => const OnboardingPage(),
      },
      home: FutureBuilder<BusinessData?>(
        future: database.getBusiness(),
        builder: (context, snapshot) {
          // 1. While database is loading, show a splash screen
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. If data exists, go to Dashboard
          if (snapshot.hasData && snapshot.data != null) {
            return const MyHomePage(title: "Duka Yangu");
          }

          // 3. Otherwise, go to Onboarding
          return const OnboardingPage();
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Initialize the controller explicitly
    _tabController = TabController(length: 2, vsync: this);

    // Add a listener so the UI rebuilds (and highlights icons) when you swipe or tap
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Remove DefaultTabController and use our explicit _tabController
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      body: TabBarView(
        controller: _tabController, // Link the controller
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // TAB 1: DASHBOARD
          Column(
            children: [
              Header(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [TotalSales(), ActivityTabsCard()]),
                ),
              ),
            ],
          ),
          // TAB 2: ANALYTICS
          Column(
            children: [
              AnalyticHeader(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SummaryProfitCard(),
                      Padding(
                        padding: const EdgeInsets.only(right: 24.0),
                        child: Text(
                          "Expenses Breakdown",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      ExpenseBreakdownWidget(),
                      Padding(
                        padding: const EdgeInsets.only(right: 24.0),
                        child: Text(
                          "Category Management",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      CategoryManagementCard(),
                      // StockHealthWidget(),
                      Padding(
                        padding: const EdgeInsets.only(right: 24.0),
                        child: Text(
                          "Stock Health",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      StkkHealthWidget(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // ... FAB Code stays the same ...
      floatingActionButton: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF81F7D8), Color(0xFF53E1FF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF53E1FF).withValues(alpha: 0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () => _showQuickActions(context),
          child: const Icon(Icons.add, size: 35, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        height: 80,
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildTabItem(
              index: 0,
              icon: Icons.grid_view_rounded,
              label: "Dashboard",
            ),
            const SizedBox(width: 40),
            _buildTabItem(
              index: 1,
              icon: Icons.pie_chart_outline_rounded,
              label: "Analytics",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _tabController.index == index;
    final activeColor = const Color(0xFF102A43);

    return Expanded(
      child: InkWell(
        onTap: () => _tabController.animateTo(index),
        // --- BLURRED TOUCH EFFECT ---
        splashColor: activeColor.withValues(alpha: 0.00),
        highlightColor: activeColor.withValues(alpha: 0.05), // Soft glow
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? activeColor : Colors.grey,
                size: isSelected ? 28 : 24, // Subtle size pop
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? activeColor : Colors.grey,
                  // Adding a subtle shadow to text when active for "depth"
                  shadows: isSelected
                      ? [
                          Shadow(
                            color: activeColor.withValues(alpha: 0.2),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
              // Optional: Small dot indicator under the label
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  height: 4,
                  width: 4,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showQuickActions(BuildContext context) {
  // Calculate 1/4 of the screen height
  final double quarterHeight = MediaQuery.of(context).size.height * 0.25;

  showModalBottomSheet(
    context: context,
    isScrollControlled:
        true, // Allows the form to move up when the keyboard appears
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: quarterHeight,
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom:
            MediaQuery.of(context).viewInsets.bottom +
            20, // Avoid keyboard overlap
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        children: [
          // 1. Add Expense
          _buildSquareButton(
            label: "Add\nExpense",
            icon: Icons.account_balance_wallet_outlined,
            color: Colors.redAccent,
            onTap: () {
              Navigator.pop(context); // Close the Bottom Sheet first
              showTopSheet(context, ExpenseFormSheet(isEditing: false));
            },
          ),
          const SizedBox(width: 12), // Space between buttons
          // 2. New Sale
          _buildSquareButton(
            label: "New\nSale",
            icon: Icons.point_of_sale_rounded,
            color: const Color(0xFF2B8A3E), // Your Saucey Green
            onTap: () {
              Navigator.pop(context); // Close the Bottom Sheet first
              showTopSheet(context, NewSaleSheet(isEditing: false));
            },
          ),
          const SizedBox(width: 12),

          // 3. Add Stock
          _buildSquareButton(
            label: "Add\nStock",
            icon: Icons.add_box_outlined,
            color: const Color(0xFF53E1FF), // Your Saucey Blue
            onTap: () {
              Navigator.pop(context); // Close the Bottom Sheet first
              showTopSheet(context, const AddStockSheet(isEditing: false));
            },
          ),
        ],
      ),
    ),
  );
}

Widget _buildSquareButton({
  required String label,
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 100, // Makes it look squarish
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1), // Subtle tinted background
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 13,
                height: 1.1, // Tighten line height for the two-line labels
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

extension CurrencyFormatter on num {
  String toKsh() {
    return "Ksh ${NumberFormat('#,##0', 'en_US').format(this)}";
  }
}
