import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';

class NewSaleSheet extends StatefulWidget {
  final bool isEditing;
  final int? saleId;
  const NewSaleSheet({super.key, required this.isEditing, this.saleId});

  @override
  State<NewSaleSheet> createState() => _NewSaleSheetState();
}

class _NewSaleSheetState extends State<NewSaleSheet> {
  // Controllers mapped to your Sales Table
  final _qtyController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  // Track loading State
  bool _isLoading = false;

  // State for dependent dropdowns
  int? _selectedCategoryId;
  int? _selectedNameId;

  // Originals
  int? _originalSelectedStockId;
  DateTime? _selectedDate;
  int? _originalQuantity;
  int? _originalAmount;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      // Load the sale details for editing
      database.getSaleWithIds(widget.saleId!).then((result) {
        // 1. Extract the specific table classes from the TypedResult
        final saleData = result.readTable(database.sales);
        final itemData = result.readTable(database.nameIdentifier);

        setState(() {
          // 2. Use the extracted saleData for sale-specific fields
          _qtyController.text = saleData.quantity.toString();
          _amountController.text = saleData.amount.toString();
          _noteController.text = saleData.note ?? '';

          // 3. Use the joined itemData to set the Category and Name IDs
          _selectedCategoryId = itemData.category;
          _selectedNameId = itemData.id;

          // 4. Set the original quantity and amount
          _selectedDate = saleData.date;
          _originalQuantity = saleData.quantity;
          _originalAmount = saleData.amount;
          _originalSelectedStockId = saleData.refStock;
        });
      });
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.only(top: 60, left: 24, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEditing ? "Edit Sale" : "New Sale",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF102A43),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 28),
                  ),
                ],
              ),
            ),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 10,
                  bottom: keyboardHeight + 40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- REF STOCK SECTION (Category & Identifier) ---
                    _buildLabel("Select Product"),
                    Row(
                      children: [
                        // Category Dropdown
                        Expanded(child: _buildModernDropdown(context)),
                        const SizedBox(width: 12),
                        // Identifier Dropdown (refStock)
                        Expanded(child: _buildIdentifierSelector()),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // --- QUANTITY & AMOUNT ---
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Quantity"),
                              _buildField(
                                _qtyController,
                                "0",
                                Icons.add_shopping_cart,
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Total Price"),
                              _buildField(
                                _amountController,
                                "0.00",
                                Icons.sell_outlined,
                                isNumber: true,
                                prefix: "Ksh ",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // --- NOTE ---
                    _buildLabel("Sale Note (Optional)"),
                    _buildField(
                      _noteController,
                      "e.g. Discount applied...",
                      Icons.notes,
                      maxLines: 2,
                    ),

                    const SizedBox(height: 32),

                    // --- CONFIRM BUTTON ---
                    GestureDetector(
                      onTap: () async {
                        // Prevent multiple taps
                        if (_isLoading) return;

                        // Check if all fields are filled
                        if (_selectedCategoryId == null) {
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

                        if (_selectedNameId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Center(child: Text("identifier Error")),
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
                              content: Center(child: Text("Total Cost Error")),
                              backgroundColor: Colors.orange,
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              // margin: EdgeInsets.all(20),
                            ),
                          );
                          return;
                        }

                        if (_qtyController.text.isEmpty ||
                            _qtyController.text == "0" ||
                            int.tryParse(_qtyController.text) == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Center(child: Text("Quantity Error")),
                              backgroundColor: Colors.orange,
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              // margin: EdgeInsets.all(20),),
                            ),
                          );
                          return;
                        }
                        // Database Operation
                        widget.isEditing ? updateSaleOnDb() : addSaleToDb();
                      },
                      child: Container(
                        height: 60,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color.fromARGB(255, 90, 239, 199),
                              Colors.green,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF53E1FF,
                              ).withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            widget.isEditing ? "Update Sale" : "Confirm Sale",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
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

  // --- HELPERS ---
  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.blueGrey,
      ),
    ),
  );

  Widget _buildField(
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
        prefixIcon: Icon(icon, color: Colors.green, size: 20),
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

  Widget _buildModernDropdown(BuildContext context) {
    return StreamBuilder<List<Category>>(
      stream: database.stockCategories(), // From your AppDatabase
      builder: (context, snapshot) {
        final List<Category> categories = snapshot.data ?? [];
        final bool isEmpty = categories.isEmpty;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isEmpty ? Colors.grey[200] : const Color(0xFFF0F4F8),
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: _selectedCategoryId,
              hint: Text(
                isEmpty ? "No Categories Found" : "Select Category",
                style: TextStyle(fontSize: 12),
              ),
              // DISABLE LOGIC: If list is empty, onChanged is null
              onChanged: isEmpty
                  ? null
                  : (val) {
                      setState(() {
                        _selectedCategoryId = val;
                        // clear selectedNameId
                        _selectedNameId = null;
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
        );
      },
    );
  }

  Widget _buildIdentifierSelector() {
    final bool isCategorySelected = _selectedCategoryId != null;

    return StreamBuilder<List<NameIdentifierData>>(
      // Only fetch identifiers if a category is selected
      stream: isCategorySelected
          ? database.watchIdentifiersByCategory(_selectedCategoryId!)
          : Stream<List<NameIdentifierData>>.value(<NameIdentifierData>[]),
      builder: (context, snapshot) {
        final names = snapshot.data ?? [];
        // final bool isEmpty = names.isEmpty;

        return Container(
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
                style: TextStyle(fontSize: 12),
              ),
              value: _selectedNameId,
              // Disable interaction if no category
              onChanged: !isCategorySelected
                  ? null
                  : (val) {
                      setState(() {
                        _selectedNameId = val;
                      });
                    },
              items: names.map((ni) {
                return DropdownMenuItem<int>(
                  value: ni.id,
                  child: Text(ni.name),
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
        );
      },
    );
  }

  void addSaleToDb() async {
    // 1. Basic validation

    // 2. Start loading
    setState(() => _isLoading = true);

    try {
      // 3. Perform the entire operation inside a transaction
      await database.transaction(() async {
        // A. Fetch current stock inside the transaction to get the most recent quantity
        StockData? stock = await database.getStockIdbyNameIdentifier(
          _selectedNameId!,
        );

        if (stock == null) {
          // Handle case where stock entry doesn't exist
          throw Exception("No stock found for this item.");
        }

        int qtyToSell = int.parse(_qtyController.text);

        if (stock.quantity < qtyToSell) {
          throw Exception("Not enough stock available.");
        }

        // B. Create the Sale entry using the found stock ID
        final entry = SalesCompanion.insert(
          date: DateTime.now(),
          quantity: qtyToSell,
          amount: int.parse(_amountController.text),
          note: Value(
            _noteController.text.isNotEmpty ? _noteController.text : null,
          ),
          refStock: stock.id,
        );

        // C. Record the Sale
        await database.insertSale(entry);

        int quantityLeft = stock.quantity - qtyToSell;
        // D. Update stock (Subtraction)
        await database.updateStock(
          StockCompanion(id: Value(stock.id), quantity: Value(quantityLeft)),
        );
      });

      // 4. Success! Close the sheet
      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(child: Text("Successfully added to sales order")),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
    } catch (e) {
      // 5. Error handling
      // TODO: Change error texts

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(child: Text(e.toString())),
          backgroundColor: Colors.red[400],
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
      debugPrint("Sale failed: $e");
    } finally {
      // 6. Stop loading if we are still on this screen
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void updateSaleOnDb() async {
    // 1. Basic validation

    // 2. Start loading
    setState(() => _isLoading = true);

    try {
      // 3. Perform the entire operation inside a transaction
      await database.transaction(() async {
        // A. Fetch current stock inside the transaction to get the most recent quantity
        StockData? stock = await database.getStockIdbyNameIdentifier(
          _selectedNameId!,
        );
        if (stock == null) {
          // Handle case where stock entry doesn't exist
          throw Exception("No stock found for this item.");
        }

        debugPrint("\nStock ID: $stock\n");

        final entry = SalesCompanion(
          id: Value(widget.saleId!),
          date: Value(_selectedDate!),
          quantity: Value(int.parse(_qtyController.text)),
          amount: Value(int.parse(_amountController.text)),
          note: Value(
            _noteController.text.isNotEmpty ? _noteController.text : null,
          ),
          refStock: Value(stock.id),
        );

        // Confirm if it is unchanged
        if (stock.id == _originalSelectedStockId &&
            _originalQuantity == int.parse(_qtyController.text) &&
            _originalAmount == int.parse(_amountController.text)) {
          debugPrint("\nNo changes detected\n");

          await database.updateSale(entry);
        } else if (stock.id == _originalSelectedStockId &&
            (_originalQuantity != int.parse(_qtyController.text) ||
                _originalAmount != int.parse(_amountController.text))) {
          debugPrint("\nQuantity or Amount changed\n");

          // Check Quantity
          if (_originalQuantity != int.parse(_qtyController.text)) {
            debugPrint("\nQuantity changed\n");

            // add back the original quantity
            int stockQuantity = stock.quantity + _originalQuantity!;

            // check that the new quantity is not more than stock quantity
            if (int.parse(_qtyController.text) > stockQuantity) {
              // Throw anexception
              throw Exception("Not enough stock available.");
            }

            // update the stock quantity
            stockQuantity = stockQuantity - int.parse(_qtyController.text);
            await database.updateStock(
              StockCompanion(
                id: Value(stock.id),
                quantity: Value(stockQuantity),
              ),
            );
            // update the sale quantity
            await database.updateSale(entry);
          } else {
            debugPrint("\nAmount changed\n");

            // The Qty is the same so no need to update the stock
            await database.updateSale(entry);
          }
        } else {
          // Different Stock entirely...
          debugPrint("\nDifferent Stock\n");
          // 1. ADD BACK the original quantity to the OLD stock
          // You need the _originalSelectedStockId to find the old stock record
          final oldStock = await database.getStockById(
            _originalSelectedStockId!,
          );
          await database.updateStock(
            StockCompanion(
              id: Value(oldStock.id),
              quantity: Value(oldStock.quantity + _originalQuantity!),
            ),
          );

          // 2. SUBTRACT from the NEW stock
          int qtyToSell = int.parse(_qtyController.text);
          if (stock.quantity < qtyToSell) {
            throw Exception("Not enough stock available.");
          }

          // 3. Update the Sale (Use updateSale, NOT insertSale, since this is an edit)
          await database.updateSale(entry);

          // 4. Update the new stock quantity
          await database.updateStock(
            StockCompanion(
              id: Value(stock.id),
              quantity: Value(stock.quantity - qtyToSell),
            ),
          );
        }
      });

      // 4. Success! Close the sheet
      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(
            child: Text(
              widget.isEditing
                  ? "Successfully updated"
                  : "Successfully added to sales order",
            ),
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
    } catch (e) {
      // 5. Error handling
      // TODO: Change error texts
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(child: Text(e.toString())),
          backgroundColor: Colors.red[400],
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // margin: EdgeInsets.all(20),),
        ),
      );
      debugPrint("fail: $e");
    } finally {
      // 6. Stop loading if we are still on this screen
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
