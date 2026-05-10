import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ─── Category Store ───────────────────────────────────────────────────────────

const List<String> _defaultCategories = [
  'Electronics', 'Furniture', 'Clothing', 'Food & Beverage',
  'Office Supplies', 'Tools & Hardware', 'Sports & Outdoors',
  'Health & Beauty', 'Toys & Games', 'Other',
];

class CategoryStore {
  static final List<String> _categories = List.from(_defaultCategories);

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
    if (t.isNotEmpty && !_categories.contains(t)) _categories.add(t);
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
  String _categoryFilter = 'All Categories';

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

    final categories = [
      'All Categories',
      ...{...prov.products.map((p) => p.category).where((c) => c.isNotEmpty)}
    ];
    if (!categories.contains(_categoryFilter)) {
      _categoryFilter = 'All Categories';
    }

    final filtered = prov.products.where((p) {
      final matchSearch =
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
              p.sku.toLowerCase().contains(_search.toLowerCase()) ||
              p.category.toLowerCase().contains(_search.toLowerCase());
      final matchCat = _categoryFilter == 'All Categories' ||
          p.category == _categoryFilter;
      return matchSearch && matchCat;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Products',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const Text('Overview › Products',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 16),

          // ── Toolbar ──────────────────────────────────────────────
          Row(children: [
            SizedBox(
              width: 220,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  prefixIcon: const Icon(Icons.search, size: 16, color: AppTheme.textSecondary),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _categoryFilter,
                  isDense: true,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _categoryFilter = v!),
                ),
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              icon: const Icon(Icons.category_outlined, size: 16),
              label: const Text('Categories'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
              onPressed: () async {
                await showDialog(context: context, builder: (_) => const _ManageCategoriesDialog());
                setState(() {});
              },
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('+ Add Product'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
              onPressed: () => showDialog(context: context, builder: (_) => const _ProductFormDialog()),
            ),
          ]),
          const SizedBox(height: 16),

          // ── Table ────────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: prov.isLoading
                ? const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                : filtered.isEmpty
                ? const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('No products found', style: TextStyle(color: AppTheme.textSecondary))))
                : Column(children: [
              // Headers
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
                child: Row(children: const [
                  SizedBox(width: 70, child: Text('SKU', style: _hStyle)),
                  Expanded(flex: 4, child: Text('PRODUCT NAME', style: _hStyle)),
                  Expanded(flex: 2, child: Text('CATEGORY', style: _hStyle)),
                  SizedBox(width: 90, child: Text('COST PRICE', style: _hStyle)),
                  SizedBox(width: 90, child: Text('SELL PRICE', style: _hStyle)),
                  SizedBox(width: 60, child: Text('STOCK', style: _hStyle)),
                  Expanded(flex: 2, child: Text('SUPPLIER', style: _hStyle)),
                  SizedBox(width: 90, child: Text('STATUS', style: _hStyle)),
                  SizedBox(width: 72, child: Text('ACTIONS', style: _hStyle)),
                ]),
              ),
              ...filtered.map((p) => _ProductRow(
                  product: p,
                  onEdit: () => showDialog(context: context, builder: (_) => _ProductFormDialog(existing: p)),
                  onDelete: () async {
                    final ok = await showConfirmDialog(context, title: 'Delete Product', message: 'Delete "${p.name}"?');
                    if (ok && context.mounted) {
                      await context.read<ProductsProvider>().deleteProduct(p.id!);
                      showAppSnackbar(context, 'Product deleted');
                    }
                  })),
            ]),
          ),
        ],
      ),
    );
  }

  static const _hStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textSecondary, letterSpacing: 0.5);
}

// ─── Product Row ──────────────────────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ProductRow({required this.product, required this.onEdit, required this.onDelete});

  Color get _categoryColor {
    switch (product.category.toLowerCase()) {
      case 'electronics': return const Color(0xFF3B82F6);
      case 'clothing': return const Color(0xFF8B5CF6);
      case 'furniture': return const Color(0xFF10B981);
      case 'food & beverage':
      case 'food': return const Color(0xFFF59E0B);
      default: return const Color(0xFF6B7280);
    }
  }

  bool get _isLowStock => product.stock > 0 && product.stock <= product.reorderLevel;
  bool get _isOutOfStock => product.stock == 0;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _isOutOfStock ? 'Out of Stock' : _isLowStock ? 'Low Stock' : 'In Stock';
    final statusColor = _isOutOfStock ? AppTheme.error : _isLowStock ? Colors.orange : AppTheme.success;

    // Margin % from cost to sell
    final margin = product.costPrice > 0 && product.sellPrice > 0
        ? (((product.sellPrice - product.costPrice) / product.sellPrice) * 100).round()
        : 0;

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(children: [
          SizedBox(width: 70, child: Text(product.sku, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
          Expanded(flex: 4, child: Text(product.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _categoryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(product.category, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _categoryColor), overflow: TextOverflow.ellipsis),
            ),
          ),
          // Cost Price
          SizedBox(width: 90, child: Text('\$${product.costPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13))),
          // Sell Price with margin
          SizedBox(
            width: 90,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('\$${product.sellPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
                if (margin > 0)
                  Text('$margin% margin', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          SizedBox(
            width: 60,
            child: Text('${product.stock}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                    color: _isLowStock || _isOutOfStock ? statusColor : AppTheme.textPrimary)),
          ),
          Expanded(flex: 2, child: Text(product.supplier, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
          SizedBox(
            width: 90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(statusLabel, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor)),
            ),
          ),
          SizedBox(
            width: 72,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _ActionBtn(icon: Icons.menu, onTap: onEdit),
              const SizedBox(width: 6),
              _ActionBtn(icon: Icons.close, color: AppTheme.error, onTap: onDelete),
            ]),
          ),
        ]),
      ),
      Divider(height: 1, color: Colors.grey.shade100),
    ]);
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: color ?? AppTheme.textSecondary),
      ),
    );
  }
}

// ─── Manage Categories Dialog ─────────────────────────────────────────────────

class _ManageCategoriesDialog extends StatefulWidget {
  const _ManageCategoriesDialog();
  @override
  State<_ManageCategoriesDialog> createState() => _ManageCategoriesDialogState();
}

class _ManageCategoriesDialogState extends State<_ManageCategoriesDialog> {
  final _ctrl = TextEditingController();
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _add() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    setState(() { CategoryStore.add(name); _ctrl.clear(); });
  }

  Future<void> _rename(String old) async {
    final ctrl = TextEditingController(text: old);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Category'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Category Name'), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Rename')),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) setState(() => CategoryStore.rename(old, result));
  }

  @override
  Widget build(BuildContext context) {
    final cats = CategoryStore.all;
    return AlertDialog(
      title: const Row(children: [
        Icon(Icons.category_outlined, size: 20, color: AppTheme.primary),
        SizedBox(width: 8),
        Text('Manage Categories'),
      ]),
      content: SizedBox(
        width: 380, height: 420,
        child: Column(children: [
          Row(children: [
            Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(labelText: 'New Category', isDense: true), onSubmitted: (_) => _add())),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _add, child: const Text('Add')),
          ]),
          const SizedBox(height: 12),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: cats.length,
              itemBuilder: (_, i) {
                final cat = cats[i];
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.label_outline, size: 18, color: AppTheme.primary),
                  title: Text(cat, style: const TextStyle(fontSize: 14)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 16, color: AppTheme.textSecondary), onPressed: () => _rename(cat)),
                    IconButton(icon: const Icon(Icons.delete_outline, size: 16, color: AppTheme.error), onPressed: () => setState(() => CategoryStore.remove(cat))),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
      actions: [ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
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
  late final TextEditingController _name, _sku, _costPrice, _sellPrice, _reorder, _initialStock;
  String? _selectedCategory;
  Supplier? _selectedSupplier;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _sku = TextEditingController(text: p?.sku ?? '');
    // ── Two separate controllers — no sharing ────────────────────
    _costPrice = TextEditingController(text: p?.costPrice != null ? p!.costPrice.toStringAsFixed(2) : '0.00');
    _sellPrice = TextEditingController(text: p?.sellPrice != null ? p!.sellPrice.toStringAsFixed(2) : '0.00');
    _reorder = TextEditingController(text: p?.reorderLevel.toString() ?? '10');
    _initialStock = TextEditingController(text: p?.stock.toString() ?? '0');

    if (p?.category != null && p!.category.isNotEmpty) {
      CategoryStore.add(p.category);
      _selectedCategory = p.category;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = widget.existing;
    if (p?.supplier != null && p!.supplier.isNotEmpty && _selectedSupplier == null) {
      try {
        _selectedSupplier = context.read<SuppliersProvider>().suppliers.firstWhere((s) => s.name == p.supplier);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _sku, _costPrice, _sellPrice, _reorder, _initialStock]) c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final cost = double.tryParse(_costPrice.text.trim()) ?? 0;
      final sell = double.tryParse(_sellPrice.text.trim()) ?? 0;
      final product = Product(
        name: _name.text.trim(),
        sku: _sku.text.trim(),
        category: _selectedCategory ?? '',
        costPrice: cost,
        sellPrice: sell,
        stock: widget.existing?.stock ?? (int.tryParse(_initialStock.text.trim()) ?? 0),
        reorderLevel: int.tryParse(_reorder.text.trim()) ?? 10,
        status: 'Active',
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
        showAppSnackbar(context, widget.existing != null ? 'Product updated' : 'Product added');
      }
    } catch (e) {
      if (mounted) showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final cats = CategoryStore.all;
    final suppliers = context.watch<SuppliersProvider>().suppliers;
    if (_selectedCategory != null && !cats.contains(_selectedCategory)) _selectedCategory = null;

    // Live margin calculation
    final cost = double.tryParse(_costPrice.text) ?? 0;
    final sell = double.tryParse(_sellPrice.text) ?? 0;
    final margin = sell > 0 && cost < sell ? (((sell - cost) / sell) * 100).round() : 0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
              child: Row(children: [
                Text(widget.existing != null ? 'Edit Product' : 'Add New Product',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => Navigator.pop(context)),
              ]),
            ),
            const Divider(),

            // Form
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name + SKU
                    Row(children: [
                      Expanded(child: _formField(_name, 'Product Name *', hint: 'e.g. Wireless Headphones')),
                      const SizedBox(width: 16),
                      Expanded(child: _formField(_sku, 'SKU *', hint: 'e.g. EL-001')),
                    ]),
                    const SizedBox(height: 12),

                    // Category + Supplier
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Category *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            decoration: _dropDeco('Select category'),
                            isExpanded: true,
                            items: cats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (v) => setState(() => _selectedCategory = v),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ]),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Supplier', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<Supplier>(
                            value: _selectedSupplier,
                            decoration: _dropDeco('Select supplier'),
                            isExpanded: true,
                            items: suppliers.map((s) => DropdownMenuItem(value: s, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (v) => setState(() => _selectedSupplier = v),
                          ),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 12),

                    // Cost Price + Sell Price — SEPARATE controllers
                    Row(children: [
                      Expanded(child: _formField(_costPrice, 'Cost Price (\$)', hint: '0.00', isNum: true,
                          onChanged: (_) => setState(() {}))), // rebuild for margin
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Selling Price (\$)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                          const SizedBox(height: 4),
                          TextFormField(
                            controller: _sellPrice,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}), // rebuild for margin
                            decoration: InputDecoration(
                              hintText: '0.00',
                              hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              // Show live margin hint
                              suffixText: margin > 0 ? '$margin%' : null,
                              suffixStyle: const TextStyle(fontSize: 11, color: AppTheme.success),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            ),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              if (n == null) return 'Enter a valid price';
                              final c = double.tryParse(_costPrice.text) ?? 0;
                              if (n > 0 && c > 0 && n < c) return 'Sell price < cost price';
                              return null;
                            },
                          ),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 12),

                    // Initial Stock + Min Stock Level
                    Row(children: [
                      Expanded(
                        child: widget.existing != null
                            ? _readOnlyField('Initial Stock', '${widget.existing!.stock} (managed via PO)')
                            : _formField(_initialStock, 'Initial Stock', hint: '0', isNum: true),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: _formField(_reorder, 'Min Stock Level', hint: '10', isNum: true)),
                    ]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E293B), foregroundColor: Colors.white),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(widget.existing != null ? 'Update Product' : 'Add Product'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formField(TextEditingController c, String label, {String? hint, bool isNum = false, ValueChanged<String>? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        TextFormField(
          controller: c,
          keyboardType: isNum ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
          ),
          validator: label.contains('*') ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null,
        ),
      ],
    );
  }

  Widget _readOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
          child: Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ),
      ],
    );
  }

  InputDecoration _dropDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
  );
}