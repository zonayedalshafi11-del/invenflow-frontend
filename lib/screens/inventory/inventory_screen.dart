import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';
  String _categoryFilter = 'All Categories';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchInventory();
      context.read<ProductsProvider>().fetchProducts();
      context.read<WarehousesProvider>().fetchWarehouses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final invProv = context.watch<InventoryProvider>();
    final products = context.watch<ProductsProvider>().products;

    // ── Computed stats ──────────────────────────────────────────────
    final totalQty = products.fold<int>(0, (s, p) => s + p.stock);
    final lowStockCount =
        products.where((p) => p.stock <= p.reorderLevel).length;
    final inventoryValue =
    products.fold<double>(0, (s, p) => s + p.price * p.stock);

    // ── Category list for filter ────────────────────────────────────
    final categories = [
      'All Categories',
      ...{...products.map((p) => p.category).where((c) => c.isNotEmpty)}
    ];

    // ── Filter products ─────────────────────────────────────────────
    final filtered = products.where((p) {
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
          // ── Page title ──────────────────────────────────────────
          const Text('Inventory',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Text('Overview › Inventory',
              style: TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 20),

          // ── Stat cards ──────────────────────────────────────────
          Row(
            children: [
              _buildStatCard('TOTAL PRODUCTS', '${products.length}',
                  null),
              const SizedBox(width: 16),
              _buildStatCard('TOTAL QUANTITY', '$totalQty', null),
              const SizedBox(width: 16),
              _buildStatCard(
                  'LOW STOCK ITEMS', '$lowStockCount', AppTheme.error),
              const SizedBox(width: 16),
              _buildStatCard('INVENTORY VALUE',
                  '\$${inventoryValue.toStringAsFixed(2)}', null),
            ],
          ),
          const SizedBox(height: 24),

          // ── Table card ──────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Table header bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      const Text('Inventory Overview',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      // Category filter
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          border:
                          Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _categoryFilter,
                            isDense: true,
                            style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textPrimary),
                            items: categories
                                .map((c) => DropdownMenuItem(
                                value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) => setState(
                                    () => _categoryFilter = v!),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Search
                      SizedBox(
                        width: 220,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search inventory...',
                            hintStyle: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary),
                            prefixIcon: const Icon(Icons.search,
                                size: 16,
                                color: AppTheme.textSecondary),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: Colors.grey.shade300),
                            ),
                          ),
                          onChanged: (v) =>
                              setState(() => _search = v),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Column headers
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  child: Row(children: const [
                    SizedBox(
                        width: 72,
                        child: Text('SKU',
                            style: _headerStyle)),
                    Expanded(
                        flex: 3,
                        child: Text('PRODUCT',
                            style: _headerStyle)),
                    Expanded(
                        flex: 2,
                        child: Text('CATEGORY',
                            style: _headerStyle)),
                    Expanded(
                        flex: 3,
                        child: Text('STOCK',
                            style: _headerStyle)),
                    SizedBox(
                        width: 72,
                        child: Text('MIN STOCK',
                            style: _headerStyle)),
                    SizedBox(
                        width: 64,
                        child: Text('REORDER',
                            style: _headerStyle)),
                    SizedBox(
                        width: 80,
                        child: Text('AVG COST',
                            style: _headerStyle)),
                    SizedBox(
                        width: 90,
                        child: Text('VALUE',
                            style: _headerStyle)),
                    SizedBox(
                        width: 90,
                        child: Text('STATUS',
                            style: _headerStyle)),
                  ]),
                ),

                const Divider(height: 1),

                // Product rows
                if (invProv.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                        child: Text('No products found',
                            style: TextStyle(
                                color: AppTheme.textSecondary))),
                  )
                else
                  ...filtered.map((p) => _ProductRow(product: p)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color? valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: valueColor ?? AppTheme.textPrimary)),
          ],
        ),
      ),
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppTheme.textSecondary,
    letterSpacing: 0.5,
  );
}

// ─── Product Row ──────────────────────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final Product product;
  const _ProductRow({required this.product});

  Color get _statusColor {
    if (product.stock == 0) return AppTheme.error;
    if (product.stock <= product.reorderLevel) return Colors.orange;
    return AppTheme.success;
  }

  String get _statusLabel {
    if (product.stock == 0) return 'Out of Stock';
    if (product.stock <= product.reorderLevel) return 'Low Stock';
    return 'In Stock';
  }

  bool get _needsReorder => product.stock <= product.reorderLevel;

  @override
  Widget build(BuildContext context) {
    final maxStock =
    product.reorderLevel > 0 ? product.reorderLevel * 4 : 100;
    final fillRatio = (product.stock / maxStock).clamp(0.0, 1.0);
    final barColor = _statusColor;
    final value = product.price * product.stock;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 12),
          child: Row(
            children: [
              // SKU
              SizedBox(
                width: 72,
                child: Text(product.sku,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary)),
              ),
              // Product name
              Expanded(
                flex: 3,
                child: Text(product.name,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary),
                    overflow: TextOverflow.ellipsis),
              ),
              // Category badge
              Expanded(
                flex: 2,
                child: _CategoryBadge(product.category),
              ),
              // Stock bar + number
              Expanded(
                flex: 3,
                child: Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fillRatio,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${product.stock}',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
              // Min Stock
              SizedBox(
                width: 72,
                child: Text('${product.reorderLevel}',
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary)),
              ),
              // Reorder needed?
              SizedBox(
                width: 64,
                child: _needsReorder
                    ? Row(children: const [
                  Icon(Icons.warning_amber_rounded,
                      size: 13, color: Colors.orange),
                  SizedBox(width: 3),
                  Text('Yes',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange)),
                ])
                    : const Text('No',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary)),
              ),
              // Avg Cost (price)
              SizedBox(
                width: 80,
                child: Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13)),
              ),
              // Value
              SizedBox(
                width: 90,
                child: Text(
                    '\$${value.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
              ),
              // Status badge
              SizedBox(
                width: 90,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(_statusLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _statusColor)),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, indent: 20, endIndent: 20),
      ],
    );
  }
}

// ─── Category Badge ───────────────────────────────────────────────────────────

class _CategoryBadge extends StatelessWidget {
  final String category;
  const _CategoryBadge(this.category);

  Color get _color {
    switch (category.toLowerCase()) {
      case 'electronics':
        return const Color(0xFF3B82F6);
      case 'clothing':
        return const Color(0xFF8B5CF6);
      case 'furniture':
        return const Color(0xFF10B981);
      case 'food & beverage':
      case 'food':
        return const Color(0xFFF59E0B);
      case 'office supplies':
        return const Color(0xFF6366F1);
      case 'tools & hardware':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category.isEmpty ? 'Uncategorized' : category,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _color),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ─── Form Dialog (kept for Add Record button) ─────────────────────────────────

class _InventoryFormDialog extends StatefulWidget {
  final Inventory? existing;
  const _InventoryFormDialog({this.existing});

  @override
  State<_InventoryFormDialog> createState() =>
      _InventoryFormDialogState();
}

class _InventoryFormDialogState extends State<_InventoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qty;
  Product? _selectedProduct;
  Warehouse? _selectedWarehouse;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _qty = TextEditingController(
        text: e != null ? e.totalQuantity.toString() : '');
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final e = widget.existing;
    if (e != null) {
      final products = context.read<ProductsProvider>().products;
      final warehouses = context.read<WarehousesProvider>().warehouses;
      if (_selectedProduct == null && e.productId != null) {
        try {
          _selectedProduct =
              products.firstWhere((p) => p.id == e.productId);
        } catch (_) {}
      }
      if (_selectedWarehouse == null && e.warehouseId != null) {
        try {
          _selectedWarehouse =
              warehouses.firstWhere((w) => w.id == e.warehouseId);
        } catch (_) {}
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final inv = Inventory(
        productId: _selectedProduct?.id,
        productName: _selectedProduct?.name ?? '',
        warehouseId: _selectedWarehouse?.id,
        warehouseName: _selectedWarehouse?.name ?? '',
        totalQuantity: int.parse(_qty.text.trim()),
      );
      final prov = context.read<InventoryProvider>();
      if (widget.existing != null) {
        await prov.updateInventory(widget.existing!.id!, inv);
      } else {
        await prov.addInventory(inv);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Saved successfully');
      }
    } catch (e) {
      if (mounted)
        showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products;
    final warehouses = context.watch<WarehousesProvider>().warehouses;

    return AlertDialog(
      title: Text(
          widget.existing != null ? 'Edit Inventory' : 'Add Record'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<Product>(
                  value: _selectedProduct,
                  decoration:
                  const InputDecoration(labelText: 'Product'),
                  isExpanded: true,
                  items: products
                      .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.name,
                          overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedProduct = v),
                  validator: (v) =>
                  v == null ? 'Please select a product' : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<Warehouse>(
                  value: _selectedWarehouse,
                  decoration:
                  const InputDecoration(labelText: 'Warehouse'),
                  isExpanded: true,
                  items: warehouses
                      .map((w) => DropdownMenuItem(
                      value: w,
                      child: Text(w.name,
                          overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedWarehouse = v),
                  validator: (v) =>
                  v == null ? 'Please select a warehouse' : null,
                ),
              ),
              TextFormField(
                controller: _qty,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: 'Total Quantity'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 0)
                    return 'Enter a valid quantity';
                  return null;
                },
              ),
            ],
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
              child: CircularProgressIndicator(strokeWidth: 2))
              : Text(widget.existing != null ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}