import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/database/tables.dart';
import 'package:local_sales/main.dart';

/// Shows a widget as a top sheet.
///
/// The widget is given an absolute size of the screen minus the
/// status bar. The widget is slid from the top of the screen down to
/// its final position when the top sheet is shown.
///
/// When the top sheet is closed, the widget slides back up to the top
/// of the screen.
///
/// The background behind the top sheet is darkened to 54% opacity.
///
/// The top sheet transitions in and out with a cubic ease-out curve.
///
/// The top sheet is dismissible by tapping outside the sheet.
///
/// The top sheet is built using a [PageRoute] with [PageRouteBuilder]
/// and [SlideTransition] to achieve the slide-in effect.
void showTopSheet(BuildContext context, Widget child) {
  Navigator.push(
    context,
    PageRouteBuilder(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, _, __) => child,
      transitionsBuilder: (context, animation, _, child) {
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0, -1), // Start off-screen
                end: Offset.zero, // End at top
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        );
      },
    ),
  );
}

class ExpenseFormSheet extends StatefulWidget {
  final bool isEditing;
  final int? expenseId;

  const ExpenseFormSheet({super.key, required this.isEditing, this.expenseId});

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int? selectedCategoryId;
  bool _isLoading = false;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      // Load the expense details for editing
      database.getLogisticalExpenseById(widget.expenseId!).then((expense) {
        setState(() {
          _amountController.text = expense.amount.toString();
          _noteController.text = expense.note.toString();
          selectedCategoryId = expense.category;
          selectedDate = expense.date;
        });
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine how much space the keyboard is taking
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(0, 0, 0, 0),
      body: Container(
        // Constrain height so it doesn't cover 100% of the screen unnecessarily
        constraints: BoxConstraints(maxHeight: screenHeight * 0.8),
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Shrinks to content
          children: [
            // Fixed Header (Stays put while scrolling)
            Padding(
              padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEditing ? "Edit Expense" : "New Expense",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            // Scrollable Form Area
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom:
                      keyboardHeight +
                      20, // THE FIX: Pushes content above keyboard
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildFieldLabel("How much did you spend?"),
                    TextField(
                      autofocus: true, // Pops keyboard immediately
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        prefixText: "Ksh ",
                        filled: true,
                        fillColor: Colors.red.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    _buildFieldLabel("Category"),
                    _buildModernDropdownE(context),

                    const SizedBox(height: 20),
                    _buildFieldLabel("Note"),
                    TextField(
                      controller: _noteController,
                      maxLines: 2,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        hintText: "Sema kitu ...",
                        filled: true,
                        fillColor: const Color(0xFFF0F4F8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          // Prevents multiple clicks
                          if (_isLoading) return;
                          // Checks before saving
                          if (selectedCategoryId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please select a category"),
                                backgroundColor: Colors.orange,
                                duration: Duration(seconds: 2),
                                // behavior: SnackBarBehavior.floating,
                                // margin: EdgeInsets.all(20),),
                              ),
                            );
                            return;
                          }

                          if (_amountController.text.isEmpty ||
                              _amountController.text == "0" ||
                              int.tryParse(_amountController.text) == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Amount Error"),
                                backgroundColor: Colors.orange,
                                duration: Duration(seconds: 2),
                                // behavior: SnackBarBehavior.floating,
                                // margin: EdgeInsets.all(20),),
                              ),
                            );
                            return;
                          }
                          // Saves
                          widget.isEditing
                              ? _updateDatabase()
                              : _saveToDatabase();

                          // Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          widget.isEditing
                              ? "Update Expense"
                              : "Record Expense",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        label,
        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildModernDropdownE(BuildContext context) {
    return StreamBuilder<List<Category>>(
      stream: database.logisticsCategories(), // From your AppDatabase
      builder: (context, snapshot) {
        final List<Category> categories = snapshot.data ?? [];
        final bool isEmpty = categories.isEmpty;

        return Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isEmpty ? Colors.grey[200] : const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: selectedCategoryId,
                    hint: Text(
                      isEmpty ? "No Categories Found" : "Select Category",
                    ),
                    // DISABLE LOGIC: If list is empty, onChanged is null
                    onChanged: isEmpty
                        ? null
                        : (val) => setState(() => selectedCategoryId = val),
                    items: categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id, // Primary key from Categories table
                        child: Text(cat.name),
                      );
                    }).toList(),
                    borderRadius: BorderRadius.circular(
                      20,
                    ), // Rounds the pop-up menu corners
                    dropdownColor: Colors.white, // Clean background
                    elevation: 8, // Softer shadow for the menu
                    menuMaxHeight: 300, // Prevents the menu from being too long
                    alignment: AlignmentDirectional.centerStart,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(
                  alpha: 0.1,
                ), // Tinted to match theme
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => _showAddCategoryDialog(context),
                icon: const Icon(Icons.add_rounded, color: Colors.redAccent),
                tooltip: "Add Category",
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final TextEditingController categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "New Category",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: categoryController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: "e.g. Marketing",
            filled: true,
            fillColor: const Color(0xFFF0F4F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              // Capitalize first letter
              categoryController.text =
                  categoryController.text[0].toUpperCase() +
                  categoryController.text.substring(1);
              _saveNewCatToDBLog(categoryController);
              // cleanup
              categoryController.clear();
              Navigator.pop(context);
            },
            child: const Text("Create", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _saveNewCatToDBLog(TextEditingController cat) async {
    String data = cat.text;
    // Use the .insert constructor for cleaner code
    try {
      // 1. Perform the insert
      int newId = await database.insertCategory(
        CategoriesCompanion.insert(
          name: data,
          categoryType: CategoryType.logistics,
        ),
      );

      // 2. Check if the user is still looking at the screen
      if (!mounted) return;

      // 3. Update the UI with the new ID
      setState(() {
        selectedCategoryId = newId;
      });

      // 4. Close the dialog
    } catch (e) {
      // Handle errors (e.g., show a SnackBar)
      debugPrint("Insertion failed: $e");
    }

    cat.clear();
  }

  void _saveToDatabase() async {
    setState(() => _isLoading = true);
    final entry = LogisticalExpensesCompanion.insert(
      category: selectedCategoryId!,
      amount: int.parse(_amountController.text),
      note: Value(_noteController.text),
      date: DateTime.now(),
    );
    debugPrint(entry.toString());
    try {
      debugPrint("Inserting...");
      await database.insertLogisticalExpense(entry);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Expense added"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            // margin: EdgeInsets.all(20),),
          ),
        );
      }
      if (mounted) return Navigator.pop(context);
    } catch (e) {
      // Handle errors (e.g., show a SnackBar)
      debugPrint("Insertion failed: $e");
    } finally {
      debugPrint("Insertion process completed");
      setState(() => _isLoading = false);
    }
  }

  void _updateDatabase() async {
    setState(() => _isLoading = true);

    // 1. Create a companion for the update.
    // You MUST pass the ID of the existing record so Drift knows which row to target.
    final entry = LogisticalExpensesCompanion(
      id: Value(widget.expenseId!),
      category: Value(selectedCategoryId!),
      amount: Value(int.parse(_amountController.text)),
      note: Value(_noteController.text),
      date: Value(
        selectedDate!,
      ), // Usually, you keep the original date, but you can update it if needed
    );

    debugPrint("Updating: ${entry.toString()}");

    try {
      debugPrint("Updating record in database...");

      // 2. Call the update method from your database class
      // This typically maps to: (update(logisticalExpenses)..where((t) => t.id.equals(entry.id.value))).write(entry)
      await database.updateLogisticalExpenseAlt(entry);

      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(child: Text("Edit Succesful")),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
    } catch (e) {
      debugPrint("Update failed: $e");
      // Optional: Show a SnackBar to the user here
    } finally {
      debugPrint("Update process finished");
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
