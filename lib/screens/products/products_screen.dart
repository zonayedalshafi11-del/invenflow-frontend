import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ─── Category Store ───────────────────────────────────────────────────────────

const List<String> _defaultCategories = [
  'Electronics',
  'Furniture',
  'Clothing',
  'Food & Beverage',
  'Office Supplies',
  'Tools & Hardware',
  'Sports & Outdoors',
  'Health & Beauty',
  'Toys & Games',
  'Other',
];

class CategoryStore {
  static final List<String> _categories = List.from(_defaultCategories);

  // Always return a deduplicated sorted list — prevents dropdown crash
  static List<String> get all {
    final seen = <String>{};
    final unique = <String>[];
    for (final c in _categories) {
      if (seen.add(c)) unique.add(c);
    }
    unique.sort();
    return List.unmodifiable(unique);
  }

  static void add(String name) {
    final t = name.trim();
    if (t.isNotEmpty && !_categories.contains(t)) {
      _categories.add(t);
    }
  }

  static void rename(String old, String next) {
    final idx = _categories.indexOf(old);
    final t = next.trim();
    if (idx != -1 && t.isNotEmpty && !_categories.contains(t)) {
      _categories[idx] = t;
    }
  }

  static void remove(String name) => _categories.remove(name);
}

// ─── Products Screen ──────────────────────────────────────────────────────────

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsProvider>().fetchProducts();
      context.read<SuppliersProvider>().fetchSuppliers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProductsProvider>();
    final filtered = prov.products
        .where((p) =>
    p.name.toLowerCase().contains(_search.toLowerCase()) ||
        p.sku.toLowerCase().contains(_search.toLowerCase()) ||
        p.category.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Products',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 2),
                    Text('${prov.products.length} total products',
                        style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.category_outlined, size: 18),
                label: const Text('Manage Categories'),
                onPressed: () async {
                  await showDialog(
                      context: context,
                      builder: (_) => const _ManageCategoriesDialog());
                  setState(() {});
                },
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Product'),
                onPressed: () => showDialog(
                    context: context,
                    builder: (_) => const _ProductFormDialog()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppSearchBar(
              hint: 'Search by name, SKU or category...',
              onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 16),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : filtered.isEmpty
                ? const EmptyState(
                message: 'No products found',
                icon: Icons.inventory_2_outlined)
                : Card(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: filtered.length,
                separatorBuilder: (_, __) =>
                const Divider(height: 1),
                itemBuilder: (ctx, i) =>
                    _ProductTile(product: filtered[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Product Tile ─────────────────────────────────────────────────────────────

class _ProductTile extends StatelessWidget {
  final Product product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final isLow = product.stock <= product.reorderLevel;
    final isCompact = MediaQuery.of(context).size.width < 1000;

    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.inventory_2_outlined,
            color: AppTheme.primary, size: 20),
      ),
      title: Text(product.name,
          style:
          const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(
          'SKU: ${product.sku}${isCompact ? "" : " • ${product.category} • ${product.supplier}"}',
          style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 12)),
      trailing: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (!isCompact)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppTheme.textPrimary)),
                Text('Stock: ${product.stock}',
                    style: TextStyle(
                        fontSize: 12,
                        color: isLow
                            ? AppTheme.warning
                            : AppTheme.textSecondary,
                        fontWeight: isLow
                            ? FontWeight.w600
                            : FontWeight.normal)),
              ],
            ),
          StatusBadge(product.status),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) =>
                        _ProductFormDialog(existing: product));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete Product',
                    message:
                    'Are you sure you want to delete "${product.name}"?');
                if (ok && context.mounted) {
                  await context
                      .read<ProductsProvider>()
                      .deleteProduct(product.id!);
                  showAppSnackbar(context, 'Product deleted');
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete',
                      style: TextStyle(color: AppTheme.error))),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Manage Categories Dialog ─────────────────────────────────────────────────

class _ManageCategoriesDialog extends StatefulWidget {
  const _ManageCategoriesDialog();

  @override
  State<_ManageCategoriesDialog> createState() =>
      _ManageCategoriesDialogState();
}

class _ManageCategoriesDialogState extends State<_ManageCategoriesDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _add() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      CategoryStore.add(name);
      _ctrl.clear();
    });
  }

  Future<void> _rename(String old) async {
    final ctrl = TextEditingController(text: old);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Category'),
        content: TextField(
          controller: ctrl,
          decoration:
          const InputDecoration(labelText: 'Category Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Rename')),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      setState(() => CategoryStore.rename(old, result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = CategoryStore.all;
    return AlertDialog(
      title: const Row(children: [
        Icon(Icons.category_outlined,
            size: 20, color: AppTheme.primary),
        SizedBox(width: 8),
        Text('Manage Categories'),
      ]),
      content: SizedBox(
        width: 380,
        height: 420,
        child: Column(children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                    labelText: 'New Category', isDense: true),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
                onPressed: _add, child: const Text('Add')),
          ]),
          const SizedBox(height: 12),
          const Divider(),
          Expanded(
            child: cats.isEmpty
                ? const Center(
                child: Text('No categories yet.',
                    style: TextStyle(
                        color: AppTheme.textSecondary)))
                : ListView.builder(
              itemCount: cats.length,
              itemBuilder: (_, i) {
                final cat = cats[i];
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4),
                  leading: const Icon(Icons.label_outline,
                      size: 18, color: AppTheme.primary),
                  title: Text(cat,
                      style: const TextStyle(fontSize: 14)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            size: 16,
                            color: AppTheme.textSecondary),
                        tooltip: 'Rename',
                        onPressed: () => _rename(cat),
                      ),
                      IconButton(
                        icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppTheme.error),
                        tooltip: 'Delete',
                        onPressed: () => setState(
                                () => CategoryStore.remove(cat)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ]),
      ),
      actions: [
        ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done')),
      ],
    );
  }
}

// ─── Product Form Dialog ──────────────────────────────────────────────────────

class _ProductFormDialog extends StatefulWidget {
  final Product? existing;
  const _ProductFormDialog({this.existing});

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _sku, _price, _reorder;
  String _status = 'Active';
  String? _selectedCategory;
  Supplier? _selectedSupplier;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _sku = TextEditingController(text: p?.sku ?? '');
    _price = TextEditingController(
        text: p?.price != null ? p!.price.toString() : '');
    _reorder = TextEditingController(
        text: p?.reorderLevel != null
            ? p!.reorderLevel.toString()
            : '');
    // Normalize status — backend may return values not in our dropdown list
    const validStatuses = ['Active', 'Inactive', 'Low Stock'];
    final raw = p?.status ?? 'Active';
    _status = validStatuses.contains(raw) ? raw : 'Active';

    // Pre-select category — ensure it exists in the store first
    if (p?.category != null && p!.category.isNotEmpty) {
      CategoryStore.add(p.category); // safe — won't duplicate
      _selectedCategory = p.category;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = widget.existing;
    if (p?.supplier != null &&
        p!.supplier.isNotEmpty &&
        _selectedSupplier == null) {
      final suppliers = context.read<SuppliersProvider>().suppliers;
      try {
        _selectedSupplier =
            suppliers.firstWhere((s) => s.name == p.supplier);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _sku, _price, _reorder]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final product = Product(
        name: _name.text.trim(),
        sku: _sku.text.trim(),
        category: _selectedCategory ?? '',
        price: double.parse(_price.text.trim()),
        stock: widget.existing?.stock ?? 0,
        reorderLevel: int.parse(_reorder.text.trim()),
        status: _status,
        supplier: _selectedSupplier?.name ?? '',
      );
      final prov = context.read<ProductsProvider>();
      if (widget.existing != null) {
        await prov.updateProduct(widget.existing!.id!, product);
      } else {
        await prov.addProduct(product);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context,
            widget.existing != null
                ? 'Product updated'
                : 'Product added');
      }
    } catch (e) {
      if (mounted)
        showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    // Always get a fresh deduplicated list
    final cats = CategoryStore.all;
    final suppliers = context.watch<SuppliersProvider>().suppliers;

    // Safety: if selected category no longer exists in list, clear it
    if (_selectedCategory != null && !cats.contains(_selectedCategory)) {
      _selectedCategory = null;
    }

    return AlertDialog(
      title: Text(
          widget.existing != null ? 'Edit Product' : 'Add Product'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Product Name
                _field(_name, 'Product Name'),

                // SKU + Category
                Row(children: [
                  Expanded(child: _field(_sku, 'SKU')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                            labelText: 'Category'),
                        isExpanded: true,
                        items: cats
                            .map((c) => DropdownMenuItem(
                            value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedCategory = v),
                        validator: (v) =>
                        v == null ? 'Select a category' : null,
                      ),
                    ),
                  ),
                ]),

                // Price + Reorder
                Row(children: [
                  Expanded(child: _field(_price, 'Price', num: true)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _field(_reorder, 'Reorder Level',
                          num: true)),
                ]),

                // Supplier
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<Supplier>(
                    value: _selectedSupplier,
                    decoration:
                    const InputDecoration(labelText: 'Supplier'),
                    isExpanded: true,
                    items: suppliers.isEmpty
                        ? [
                      const DropdownMenuItem<Supplier>(
                        value: null,
                        child: Text('No suppliers yet',
                            style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13)),
                      )
                    ]
                        : suppliers
                        .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.name,
                          overflow:
                          TextOverflow.ellipsis),
                    ))
                        .toList(),
                    onChanged: suppliers.isEmpty
                        ? null
                        : (v) =>
                        setState(() => _selectedSupplier = v),
                    validator: (_) => _selectedSupplier == null
                        ? 'Select a supplier'
                        : null,
                  ),
                ),

                // Status
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration:
                  const InputDecoration(labelText: 'Status'),
                  items: ['Active', 'Inactive', 'Low Stock']
                      .map((s) => DropdownMenuItem(
                      value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v!),
                ),

                // Stock info (edit mode)
                if (widget.existing != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.info_outline,
                          size: 16, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Current stock: ${widget.existing!.stock} units. '
                              'Stock is updated via Purchase Orders.',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.primary),
                        ),
                      ),
                    ]),
                  ),
                ],

                if (suppliers.isEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.warning_amber_outlined,
                          size: 16, color: Colors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No suppliers found. Add a supplier first.',
                          style: TextStyle(
                              fontSize: 12, color: Colors.orange),
                        ),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
              : Text(
              widget.existing != null ? 'Update' : 'Add'),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String label,
      {bool num = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: num ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        validator: (v) =>
        v == null || v.trim().isEmpty ? 'Required' : null,
      ),
    );
  }
}