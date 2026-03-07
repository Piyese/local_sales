import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart'; // To access your global 'database'

class CategoryManagementCard extends StatefulWidget {
  const CategoryManagementCard({super.key});

  @override
  State<CategoryManagementCard> createState() => _CategoryManagementCardState();
}

class _CategoryManagementCardState extends State<CategoryManagementCard> {
  final ValueNotifier<String> _searchQuery = ValueNotifier("");

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      // height: MediaQuery.of(context).size.height * 0.5,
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
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(15),
                ),
                labelColor: Color(0xFF102A43),
                unselectedLabelColor: Colors.grey,
                tabs: [
                  Tab(text: "Stock Categories"),
                  Tab(text: "Logistics Categories"),
                ],
              ),
            ),
            // Fixed Height View
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ValueListenableBuilder<String>(
                valueListenable: _searchQuery,
                builder: (context, query, _) {
                  return TabBarView(
                    children: [
                      _CategoryList(
                        stream: database.stockCategories(), // Using your method
                        searchQuery: query,
                        isStock: true,
                      ),
                      _CategoryList(
                        stream: database
                            .logisticsCategories(), // Using your method
                        searchQuery: query,
                        isStock: false,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final Stream<List<Category>> stream;
  final String searchQuery;
  final bool isStock;

  const _CategoryList({
    required this.stream,
    required this.searchQuery,
    required this.isStock,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Category>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Client-side search filtering
        final list = snapshot.data!
            .where((c) => c.name.toLowerCase().contains(searchQuery))
            .toList();

        if (list.isEmpty) {
          return const Center(child: Text("No categories found."));
        }

        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final category = list[index];

            if (isStock) {
              // Stock Categories get the ExpansionTile for identifiers
              return _CategoryExpansionRow(category: category);
            } else {
              // Logistics Categories are flat list items
              return ListTile(
                title: Text(category.name),
                trailing: _buildActions(context, category),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildActions(BuildContext context, Category c) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit_note, color: Colors.blue),
          onPressed: () => _handleEditCategory(context, c),
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep, color: Colors.red),
          onPressed: () => _handleDeleteCategory(context, c),
        ),
      ],
    );
  }
}

class _CategoryExpansionRow extends StatelessWidget {
  final Category category;

  const _CategoryExpansionRow({required this.category});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      // Removes the default border that ExpansionTile adds when expanded
      shape: const Border(),
      collapsedShape: const Border(),
      leading: const Icon(
        Icons.inventory_2_outlined,
        color: Colors.blueGrey,
        size: 20,
      ),
      title: Text(
        category.name,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      // The Edit/Delete buttons for the Category itself
      trailing: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_note, color: Colors.blue, size: 22),
            onPressed: () => _handleEditCategory(context, category),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_sweep,
              color: Colors.redAccent,
              size: 22,
            ),
            onPressed: () => _handleDeleteCategory(context, category),
          ),
          const Icon(Icons.expand_more), // The standard dropdown arrow
        ],
      ),
      children: [
        // This StreamBuilder fetches the "Name Identifiers" for this specific category
        StreamBuilder<List<NameIdentifierData>>(
          stream: database.watchIdentifiersByCategory(category.id),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();

            final identifiers = snapshot.data!;

            if (identifiers.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "No identifiers added yet",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(top: BorderSide(color: Colors.grey.shade100)),
              ),
              child: Column(
                children: identifiers
                    .map((idnt) => _buildIdentifierItem(context, idnt))
                    .toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  // Individual Row for the Identifiers (Sub-items)
  Widget _buildIdentifierItem(BuildContext context, NameIdentifierData idnt) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 48, right: 16),
      leading: const Icon(
        Icons.subdirectory_arrow_right,
        size: 16,
        color: Colors.grey,
      ),
      title: Text(
        idnt.name,
        style: const TextStyle(fontSize: 14, color: Colors.black87),
      ),
      trailing: Wrap(
        children: [
          IconButton(
            icon: const Icon(Icons.edit, size: 18, color: Colors.blueGrey),
            onPressed: () => _handleEditIdentifier(context, idnt),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              size: 18,
              color: Colors.red.shade300,
            ),
            onPressed: () => _handleDeleteIdentifier(context, idnt),
          ),
        ],
      ),
    );
  }
}

void _handleEditCategory(BuildContext context, Category c) {
  debugPrint(c.name);
  final controller = TextEditingController(text: c.name);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Edit Category"),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(labelText: "Category Name"),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            if (controller.text.isNotEmpty) {
              await database.updateCategory(
                CategoriesCompanion(
                  id: Value(c.id),
                  name: Value(controller.text),
                ),
              );
              if (context.mounted) Navigator.pop(ctx);
            }
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}

void _handleDeleteCategory(BuildContext context, Category c) async {
  final bool inUse = await database.isCategoryInUse(c.id);

  if (!context.mounted) return;

  if (inUse) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cannot Delete"),
        content: Text(
          "This category is being used by items or expense records. Delete those first.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  final bool? confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Confirm Delete"),
      content: Text("Delete the category '${c.name}'?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text("Delete"),
        ),
      ],
    ),
  );

  if (confirm == true) {
    await database.deleteCategory(c.id);
  }
}

void _handleEditIdentifier(BuildContext context, NameIdentifierData i) {
  final controller = TextEditingController(text: i.name);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Edit Item Name"),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(labelText: "Item Name"),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            if (controller.text.isNotEmpty) {
              await database.updateNameIdentifier(
                NameIdentifierCompanion(
                  id: Value(i.id),
                  name: Value(controller.text),
                ),
              );
              if (context.mounted) Navigator.pop(ctx);
            }
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}

void _handleDeleteIdentifier(
  BuildContext context,
  NameIdentifierData idnt,
) async {
  // 1. Check if the identifier is currently in stock
  final bool inStock = await database.isIdentifierInStock(idnt.id);

  if (!context.mounted) return;

  if (inStock) {
    // 2. If it's in stock, show an alert and stop
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cannot Delete Item"),
        content: Text(
          "'${idnt.name}' is currently linked to an active stock record. "
          "Please delete the associated stock entry from the Stock History first.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  // 3. If NOT in stock, ask for confirmation to delete
  final bool? confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Confirm Deletion"),
      content: Text(
        "Are you sure you want to delete '${idnt.name}'? This action cannot be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text("Delete"),
        ),
      ],
    ),
  );

  if (confirm == true) {
    try {
      await database.deleteNameIdentifier(idnt.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("'${idnt.name}' deleted successfully.")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Could not delete: The item might have historical purchase records.",
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}
