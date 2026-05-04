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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchInventory();
      // Also load products & warehouses so the form dropdowns are populated
      context.read<ProductsProvider>().fetchProducts();
      context.read<WarehousesProvider>().fetchWarehouses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<InventoryProvider>();
    final filtered = prov.inventory
        .where((i) =>
    i.productName.toLowerCase().contains(_search.toLowerCase()) ||
        i.warehouseName.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Inventory',
            subtitle: '${prov.inventory.length} inventory records',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Record'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _InventoryFormDialog()),
            ),
          ),
          const SizedBox(height: 20),
          AppSearchBar(
              hint: 'Search by product or warehouse...',
              onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 16),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : filtered.isEmpty
                ? const EmptyState(
                message: 'No inventory records found',
                icon: Icons.warehouse_outlined)
                : Card(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) =>
                    _InventoryTile(inv: filtered[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InventoryTile extends StatelessWidget {
  final Inventory inv;
  const _InventoryTile({required this.inv});

  Color get _stockColor {
    if (inv.totalQuantity == 0) return AppTheme.error;
    if (inv.totalQuantity < 10) return Colors.orange;
    return AppTheme.success;
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.secondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.warehouse_outlined,
            color: AppTheme.secondary, size: 20),
      ),
      title: Text(inv.productName,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text('Warehouse: ${inv.warehouseName}',
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${inv.totalQuantity}',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _stockColor),
              ),
              Text(
                inv.totalQuantity == 0
                    ? 'out of stock'
                    : inv.totalQuantity < 10
                    ? 'low stock'
                    : 'units',
                style: TextStyle(fontSize: 11, color: _stockColor),
              ),
            ],
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) => _InventoryFormDialog(existing: inv));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete Record',
                    message: 'Delete this inventory record?');
                if (ok && context.mounted) {
                  await context
                      .read<InventoryProvider>()
                      .deleteInventory(inv.id!);
                  showAppSnackbar(context, 'Record deleted');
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

// ─── Form Dialog ──────────────────────────────────────────────────────────────

class _InventoryFormDialog extends StatefulWidget {
  final Inventory? existing;
  const _InventoryFormDialog({this.existing});

  @override
  State<_InventoryFormDialog> createState() => _InventoryFormDialogState();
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
    // Pre-select dropdowns when editing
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
      if (mounted) showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products;
    final warehouses = context.watch<WarehousesProvider>().warehouses;

    return AlertDialog(
      title:
      Text(widget.existing != null ? 'Edit Inventory' : 'Add Inventory'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Product dropdown (not free text) ──────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<Product>(
                  value: _selectedProduct,
                  decoration: const InputDecoration(labelText: 'Product'),
                  isExpanded: true,
                  items: products
                      .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.name,
                          overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedProduct = v),
                  validator: (v) =>
                  v == null ? 'Please select a product' : null,
                ),
              ),

              // ── Warehouse dropdown (not free text) ────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<Warehouse>(
                  value: _selectedWarehouse,
                  decoration: const InputDecoration(labelText: 'Warehouse'),
                  isExpanded: true,
                  items: warehouses
                      .map((w) => DropdownMenuItem(
                      value: w,
                      child: Text(w.name,
                          overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedWarehouse = v),
                  validator: (v) =>
                  v == null ? 'Please select a warehouse' : null,
                ),
              ),

              // ── Quantity ──────────────────────────────────────────────
              TextFormField(
                controller: _qty,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: 'Total Quantity'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 0) return 'Enter a valid quantity';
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