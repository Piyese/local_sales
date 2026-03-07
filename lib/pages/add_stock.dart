import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/database/tables.dart';
import 'package:local_sales/main.dart';

class AddStockSheet extends StatefulWidget {
  final bool isEditing;
  final int? invId;
  const AddStockSheet({super.key, required this.isEditing, this.invId});

  @override
  State<AddStockSheet> createState() => _AddStockSheetState();
}

class _AddStockSheetState extends State<AddStockSheet> {
  // Controllers for your Drift model fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  int? selectedCategoryId; // This maps to your 'category' IntColumn
  int? selectedNameId; // Tracks the ID of the chosen NameIdentifier
  String? selectedNameText; // store actual string name for the expense record

  bool _isLoading = false; // Track loading state

  // Originals
  int? _originalSelectedIdentifierId;
  DateTime? _selectedDate;
  int? _originalQuantity;
  // int? _originalAmount;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      // Load the stock details for editing
      database.getInventoryWithCategoryAndName(widget.invId!).then((result) {
        // 1. Extract the specific table classes from the TypedResult
        final invData = result.readTable(database.inventoryExpenses);
        final itemData = result.readTable(database.nameIdentifier);
        final catData = result.readTable(database.categories);

        setState(() {
          // 2. Use the extracted invData for stock-specific fields
          _nameController.text = itemData.name;
          _quantityController.text = invData.quantity.toString();
          _amountController.text = invData.amount.toString();
          _noteController.text = invData.note ?? '';

          // 3. Use the joined itemData to set the Category and Name IDs
          selectedCategoryId = catData.id;
          selectedNameId = itemData.id;

          // 4. Set the original quantity and amount
          _selectedDate = invData.date;
          _originalQuantity = invData.quantity;
          // _originalAmount = invData.amount;
          _originalSelectedIdentifierId = invData.nameIdentifier;
        });
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEditing ? "Edit Stock" : "Add Stock",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF102A43),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: keyboardHeight + 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Category (FK reference)
                    _buildFieldLabel("Category"),
                    _buildModernDropdownS(context),

                    const SizedBox(height: 20),

                    // nameIdentifier
                    _buildFieldLabel("Identifier"),
                    _buildIdentifierSelector(),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        // quantity
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel("Quantity"),
                              _buildTextField(
                                _quantityController,
                                "0",
                                Icons.numbers,
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        // amount (Total Cost)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel("Total Cost"),
                              _buildTextField(
                                _amountController,
                                "0.00",
                                Icons.payments,
                                isNumber: true,
                                prefix: "Ksh ",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // note (Nullable)
                    _buildFieldLabel("Notes (Optional)"),
                    _buildTextField(
                      _noteController,
                      "Supplier details, batch no...",
                      Icons.edit_note,
                      maxLines: 2,
                    ),

                    const SizedBox(height: 30),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF81F7D8), Color(0xFF53E1FF)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            // Prevent multiple clicksy
                            if (_isLoading) return;
                            // Checks before saving
                            if (selectedCategoryId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Center(
                                    child: Text("Please select a category"),
                                  ),

                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  // margin: EdgeInsets.all(20),
                                ),
                              );
                              return;
                            }

                            if (selectedNameId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Center(
                                    child: Text("identifier Error"),
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  // margin: EdgeInsets.all(20),
                                ),
                              );
                              return;
                            }

                            if (_amountController.text.isEmpty ||
                                _amountController.text == "0" ||
                                int.tryParse(_amountController.text) == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Center(
                                    child: Text("Total Cost Error"),
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  // margin: EdgeInsets.all(20),
                                ),
                              );
                              return;
                            }

                            if (_quantityController.text.isEmpty ||
                                _quantityController.text == "0" ||
                                int.tryParse(_quantityController.text) ==
                                    null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Center(
                                    child: Text("Quantity Error"),
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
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
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  widget.isEditing
                                      ? "Update Stock Entry"
                                      : "Confirm Stock Entry",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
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

  // --- Logic Helpers ---
  void _saveNewCatToDBStk(TextEditingController cat) async {
    String data = cat.text;
    // Use the .insert constructor for cleaner code

    try {
      // 1. Perform the insert
      int newId = await database.insertCategory(
        CategoriesCompanion.insert(
          name:
              data, // .insert usually takes raw values for non-nullable fields
          categoryType: CategoryType.stock,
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

    try {
      double qty = double.parse(_quantityController.text);
      double totalAmount = double.parse(_amountController.text);
      double avgPrice = totalAmount / qty;

      final entry = InventoryExpensesCompanion.insert(
        nameIdentifier: selectedNameId!,
        date: DateTime.now(),
        quantity: qty.toInt(),
        amount: totalAmount.toInt(),
        note: Value(_noteController.text),
        avgPrice: avgPrice,
      );

      // 3. Run Transaction
      await database.transaction(() async {
        // Step A: Record Expense
        await database.insertInventoryExpense(entry);

        // Step B: Get current stock (Safely returns null if not found)
        StockData? existingStock = await database.getStockIdbyNameIdentifier(
          selectedNameId!,
        );

        if (existingStock == null) {
          // Step C1: Create stock if it doesn't exist
          await database.insertStock(
            StockCompanion.insert(
              nameIdentifier: selectedNameId!,
              quantity: qty.toInt(),
            ),
          );
        } else {
          // Step C2: Add to existing stock
          await database.updateStock(
            StockCompanion(
              id: Value(existingStock.id),
              quantity: Value(existingStock.quantity + qty.toInt()),
            ),
          );
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Center(child: Text("New Stock Added")),
            backgroundColor: Color.fromARGB(255, 76, 175, 79),
            duration: Duration(seconds: 4),
            // behavior: SnackBarBehavior.floating,
            // margin: EdgeInsets.all(20),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      // TODO: Change error texts
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red[400],
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
      debugPrint("Error saving: $e");
    } finally {
      // 4. Reset loading state if we didn't navigate away
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // TODO: Inspect this code end-to-end
  void _updateDatabase() async {
    setState(() => _isLoading = true);

    try {
      // 1. Parse current inputs
      final int newQty = int.parse(_quantityController.text);
      final int newAmount = int.parse(_amountController.text);
      final double avgPrice = newAmount / newQty;

      // 2. Prepare the entry for the InventoryExpenses table
      final entry = InventoryExpensesCompanion(
        id: Value(widget.invId!),
        nameIdentifier: Value(selectedNameId!),
        date: Value(_selectedDate!),
        quantity: Value(newQty),
        amount: Value(newAmount),
        note: Value(_noteController.text),
        avgPrice: Value(avgPrice),
      );

      // 3. Start a Database Transaction to ensure data integrity
      // If any part fails, the entire update is rolled back.
      await database.transaction(() async {
        // --- SCENARIO A: THE ITEM (IDENTIFIER) HAS CHANGED ---
        // Example: Changing an entry from "Blue Jeans" to "Red Shirts"
        if (selectedNameId != _originalSelectedIdentifierId) {
          // Step 1: "Reverse" the old stock
          StockData? oldStock = await database.getStockIdbyNameIdentifier(
            _originalSelectedIdentifierId!,
          );

          if (oldStock != null) {
            // Check if removing the original quantity makes stock negative.
            // If it does, it means items from THIS specific purchase were already sold.
            if (oldStock.quantity - _originalQuantity! < 0) {
              throw Exception(
                "Cannot change item: You have already sold units of the original item. "
                "Delete the associated sales first.",
              );
            }

            // Deduct the original quantity from the old item's stock
            await database.updateStock(
              StockCompanion(
                id: Value(oldStock.id),
                quantity: Value(oldStock.quantity - _originalQuantity!),
              ),
            );
          }

          // Step 2: "Apply" the new stock to the new item
          StockData? newStock = await database.getStockIdbyNameIdentifier(
            selectedNameId!,
          );

          if (newStock == null) {
            // If no stock record exists for this new item yet, create one
            await database.insertStock(
              StockCompanion.insert(
                nameIdentifier: selectedNameId!,
                quantity: newQty,
              ),
            );
          } else {
            // Add the new quantity to the existing stock record
            await database.updateStock(
              StockCompanion(
                id: Value(newStock.id),
                quantity: Value(newStock.quantity + newQty),
              ),
            );
          }
        }
        // --- SCENARIO B: ITEM IS THE SAME, QUANTITY CHANGED ---
        // Example: Fixing a typo where you entered 10 units instead of 12
        else {
          StockData? currentStock = await database.getStockIdbyNameIdentifier(
            selectedNameId!,
          );
          if (currentStock == null) throw Exception("Stock record not found.");

          // CALCULATE THE DELTA (The difference between new and old)
          // If original was 10 and new is 12, delta is +2 (Add to stock)
          // If original was 10 and new is 8, delta is -2 (Subtract from stock)
          int delta = newQty - _originalQuantity!;

          // VALIDATION: Prevent negative stock
          // If we are reducing the quantity (negative delta), check if the
          // physical shelf has enough units left to accommodate the reduction.
          if (currentStock.quantity + delta < 0) {
            throw Exception(
              "Insufficient stock: You are trying to reduce this purchase by ${delta.abs()} units, "
              "but only ${currentStock.quantity} units are currently in stock.",
            );
          }

          // Update the stock by adding the delta (could be a negative number)
          await database.updateStock(
            StockCompanion(
              id: Value(currentStock.id),
              quantity: Value(currentStock.quantity + delta),
            ),
          );
        }

        // 4. FINALLY: Update the expense record itself
        // Crucial: Use 'await' so the transaction waits for completion
        await database.updateInventoryExpense(entry);
      });

      // 5. Success Feedback and Navigation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Center(child: Text("Stock Record Updated Successfully")),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      // 6. Error Handling
      debugPrint("Error updating stock: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Center(
              child: Text(e.toString().replaceAll("Exception: ", "")),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0, left: 4),
    child: Text(
      label,
      style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
    ),
  );

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isNumber = false,
    String? prefix,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixText: prefix,
        prefixIcon: Icon(icon, color: const Color(0xFF53E1FF), size: 20),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF0F4F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildModernDropdownS(BuildContext context) {
    return StreamBuilder<List<Category>>(
      stream: database.stockCategories(), // From your AppDatabase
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
                        : (val) {
                            setState(() {
                              selectedCategoryId = val;
                              // clear selectedNameId
                              selectedNameId = null;
                            });
                          },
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
                color: const Color.fromARGB(
                  255,
                  7,
                  201,
                  231,
                ).withValues(alpha: 0.5), // Tinted to match theme
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => _showAddCategoryDialog(context),
                icon: const Icon(
                  Icons.add_rounded,
                  color: Color.fromARGB(255, 52, 52, 52),
                ),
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
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF102A43),
          ),
        ),
        content: TextField(
          controller: categoryController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: "e.g. Pallazo",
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
              backgroundColor: const Color(0xFF53E1FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              // Capitalize first letter
              categoryController.text =
                  categoryController.text[0].toUpperCase() +
                  categoryController.text.substring(1);
              _saveNewCatToDBStk(categoryController);
              categoryController.clear();
              Navigator.pop(context);
            },
            child: const Text("Create", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentifierSelector() {
    final bool isCategorySelected = selectedCategoryId != null;

    return StreamBuilder<List<NameIdentifierData>>(
      // Only fetch identifiers if a category is selected
      stream: isCategorySelected
          ? database.watchIdentifiersByCategory(selectedCategoryId!)
          : Stream<List<NameIdentifierData>>.value(<NameIdentifierData>[]),
      builder: (context, snapshot) {
        final names = snapshot.data ?? [];
        // final bool isEmpty = names.isEmpty;

        return Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  // Grey out if disabled
                  color: isCategorySelected
                      ? const Color(0xFFF0F4F8)
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    hint: Text(
                      isCategorySelected
                          ? "Select Identifier"
                          : "Select Category first",
                    ),
                    value: selectedNameId,
                    // Disable interaction if no category
                    onChanged: !isCategorySelected
                        ? null
                        : (val) {
                            setState(() {
                              selectedNameId = val;
                              // Find the name string to save it to your expense record later
                              // selectedNameText = names
                              //     .firstWhere((n) => n.id == val)
                              //     .name as String?;
                            });
                          },
                    items: names.map((ni) {
                      return DropdownMenuItem<int>(
                        value: ni.id,
                        child: Text(ni.name),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Add New Identifier Button
            Container(
              decoration: BoxDecoration(
                color: isCategorySelected
                    ? const Color.fromARGB(
                        255,
                        7,
                        201,
                        231,
                      ).withValues(alpha: 0.5)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: isCategorySelected
                    ? () => _showAddNameDialog()
                    : null,
                icon: Icon(
                  Icons.add_rounded,
                  color: isCategorySelected
                      ? const Color.fromARGB(255, 39, 43, 44)
                      : Colors.grey,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddNameDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Column(
          children: [
            Text(
              "New Identifier",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF102A43),
              ),
            ),
            Text(
              "Note that this identifier will be unique to this category",
              style: TextStyle(
                color: const Color.fromARGB(255, 51, 51, 51),
                fontSize: 12,
              ),
            ),
          ],
        ), //const Text("New Identifier"),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "e.g. TPv2"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                _addIdentifiertoDb(_nameController);
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );

    // nameController.dispose();
  }

  void _addIdentifiertoDb(TextEditingController nameController) async {
    try {
      // 1. Perform the insert
      int newId = await database.insertNameIdentifier(
        NameIdentifierCompanion.insert(
          category: selectedCategoryId!,
          name: nameController.text,
        ),
      );

      // 2. Check if the user is still looking at the screen
      if (!mounted) return;

      // 3. Update the UI with the new ID
      setState(() {
        selectedNameId = newId;
      });

      // 4. Close the dialog
    } catch (e) {
      // Handle errors (e.g., show a SnackBar)
      debugPrint("Insertion failed: $e");
    }

    nameController.clear();
  }
}
