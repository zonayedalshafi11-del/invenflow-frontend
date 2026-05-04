import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SalesOrdersScreen extends StatefulWidget {
  const SalesOrdersScreen({super.key});

  @override
  State<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends State<SalesOrdersScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().fetchSalesOrders();
      context.read<CustomersProvider>().fetchCustomers();
      context.read<ProductsProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrdersProvider>();
    final filtered = prov.salesOrders
        .where((o) =>
        o.customerName.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Sales Orders',
            subtitle: '${prov.salesOrders.length} total orders',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Sale'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _SalesOrderFormDialog()),
            ),
          ),
          const SizedBox(height: 20),
          AppSearchBar(
              hint: 'Search by customer...',
              onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 16),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : filtered.isEmpty
                ? const EmptyState(
                message: 'No sales orders found',
                icon: Icons.point_of_sale_outlined)
                : Card(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) =>
                const Divider(height: 1),
                itemBuilder: (ctx, i) =>
                    _SalesOrderTile(order: filtered[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sales Order Tile ─────────────────────────────────────────────────────────

class _SalesOrderTile extends StatelessWidget {
  final SalesOrder order;
  const _SalesOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.point_of_sale_outlined,
            color: AppTheme.success, size: 20),
      ),
      title: Text('SO #${order.id} — ${order.customerName}',
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              'Date: ${order.orderDate ?? 'N/A'} • Items: ${order.items.length}',
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12)),
          if (order.items.isNotEmpty)
            Text(
              order.items.map((i) => i.productName).join(', '),
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 11),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
        ],
      ),
      isThreeLine: order.items.isNotEmpty,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('\$${(order.totalAmount ?? 0).toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppTheme.textPrimary)),
          const SizedBox(width: 12),
          StatusBadge(order.status),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) =>
                        _SalesOrderFormDialog(existing: order));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete Order',
                    message: 'Delete sales order #${order.id}?');
                if (ok && context.mounted) {
                  await context
                      .read<OrdersProvider>()
                      .deleteSalesOrder(order.id!);
                  showAppSnackbar(context, 'Order deleted');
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

// ─── Line item helper ─────────────────────────────────────────────────────────

class _LineItem {
  Product? product;
  int quantity;
  double unitPrice;

  _LineItem({this.product, this.quantity = 1, this.unitPrice = 0});

  double get subtotal => quantity * unitPrice;
}

// ─── Form Dialog ──────────────────────────────────────────────────────────────

class _SalesOrderFormDialog extends StatefulWidget {
  final SalesOrder? existing;
  const _SalesOrderFormDialog({this.existing});

  @override
  State<_SalesOrderFormDialog> createState() =>
      _SalesOrderFormDialogState();
}

class _SalesOrderFormDialogState extends State<_SalesOrderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _orderDate;
  String _status = 'COMPLETED';
  bool _saving = false;
  DateTime? _selectedOrderDate;

  Customer? _selectedCustomer;
  final List<_LineItem> _items = [];

  double get _calculatedTotal =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _orderDate = TextEditingController(text: e?.orderDate ?? '');
    _status = e?.status ?? 'COMPLETED';

    if (e?.orderDate != null) {
      try {
        _selectedOrderDate = DateTime.parse(e!.orderDate!);
      } catch (_) {}
    }

    // Pre-fill items when editing
    if (e != null && e.items.isNotEmpty) {
      for (final item in e.items) {
        _items.add(_LineItem(
          quantity: item.quantity,
          unitPrice: item.price,
        ));
      }
    } else {
      _items.add(_LineItem());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final e = widget.existing;

    // Pre-select customer
    if (e?.customerName != null &&
        e!.customerName.isNotEmpty &&
        _selectedCustomer == null) {
      final customers = context.read<CustomersProvider>().customers;
      try {
        _selectedCustomer =
            customers.firstWhere((c) => c.name == e.customerName);
      } catch (_) {}
    }

    // Match existing item products
    if (e != null && e.items.isNotEmpty) {
      final products = context.read<ProductsProvider>().products;
      for (int i = 0; i < e.items.length && i < _items.length; i++) {
        if (_items[i].product == null) {
          try {
            _items[i].product = products
                .firstWhere((p) => p.id == e.items[i].productId);
          } catch (_) {}
        }
      }
    }
  }

  @override
  void dispose() {
    _orderDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedOrderDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() {
        _selectedOrderDate = picked;
        _orderDate.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _addItem() => setState(() => _items.add(_LineItem()));

  void _removeItem(int index) {
    if (_items.length > 1) setState(() => _items.removeAt(index));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_items.any((i) => i.product == null)) {
      showAppSnackbar(context, 'Please select a product for all items',
          isError: true);
      return;
    }

    // Check stock availability
    for (final item in _items) {
      final available = item.product!.stock;
      if (item.quantity > available) {
        showAppSnackbar(
          context,
          'Not enough stock for "${item.product!.name}". '
              'Available: $available, requested: ${item.quantity}',
          isError: true,
        );
        return;
      }
    }

    setState(() => _saving = true);
    try {
      final orderItems = _items
          .map((i) => OrderItem(
        productId: i.product!.id,
        productName: i.product!.name,
        quantity: i.quantity,
        price: i.unitPrice,
      ))
          .toList();

      final order = SalesOrder(
        customerName: _selectedCustomer?.name ?? '',
        totalAmount: _calculatedTotal,
        orderDate: _orderDate.text.isEmpty ? null : _orderDate.text,
        status: _status,
        items: orderItems,
      );

      final ordersProvider = context.read<OrdersProvider>();
      final inventoryProvider = context.read<InventoryProvider>();

      if (widget.existing != null) {
        await ordersProvider.updateSalesOrder(
            widget.existing!.id!, order);
      } else {
        await ordersProvider.addSalesOrder(order);
      }

      await inventoryProvider.fetchInventory();
      // Refresh products so stock numbers update in the UI
      if (mounted) context.read<ProductsProvider>().fetchProducts();

      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Sales order saved');
      }
    } catch (e) {
      if (mounted)
        showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomersProvider>().customers;
    final products = context.watch<ProductsProvider>().products;

    return AlertDialog(
      title: Text(widget.existing != null
          ? 'Edit Sales Order'
          : 'New Sales Order'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Customer dropdown ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: customers.isEmpty
                      ? _warningBanner(
                      'No customers found. Add a customer first.')
                      : DropdownButtonFormField<Customer>(
                    value: _selectedCustomer,
                    decoration: const InputDecoration(
                        labelText: 'Customer'),
                    isExpanded: true,
                    items: customers
                        .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.name,
                          overflow:
                          TextOverflow.ellipsis),
                    ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCustomer = v),
                    validator: (_) => _selectedCustomer == null
                        ? 'Select a customer'
                        : null,
                  ),
                ),

                // ── Product Line Items ────────────────────────────────
                const Text('Order Items',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 8),

                if (products.isEmpty)
                  _warningBanner('No products found. Add products first.')
                else ...[
                  // Column headers
                  const Row(
                    children: [
                      Expanded(
                          flex: 4,
                          child: Text('Product',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600))),
                      SizedBox(width: 8),
                      SizedBox(
                          width: 56,
                          child: Text('Qty',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600))),
                      SizedBox(width: 8),
                      SizedBox(
                          width: 80,
                          child: Text('Price',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600))),
                      SizedBox(width: 8),
                      SizedBox(
                          width: 72,
                          child: Text('Subtotal',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600))),
                      SizedBox(width: 32),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Line item rows
                  ..._items.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product dropdown
                          Expanded(
                            flex: 4,
                            child: DropdownButtonFormField<Product>(
                              value: item.product,
                              decoration: const InputDecoration(
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10)),
                              isExpanded: true,
                              hint: const Text('Select',
                                  style: TextStyle(fontSize: 13)),
                              items: products
                                  .map((p) => DropdownMenuItem(
                                value: p,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(p.name,
                                          overflow: TextOverflow
                                              .ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13)),
                                    ),
                                    // Show available stock
                                    Text(' (${p.stock})',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: p.stock <= 0
                                                ? AppTheme.error
                                                : AppTheme
                                                .textSecondary)),
                                  ],
                                ),
                              ))
                                  .toList(),
                              onChanged: (p) => setState(() {
                                item.product = p;
                                if (p != null) {
                                  item.unitPrice = p.price;
                                }
                              }),
                              validator: (_) => item.product == null
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Quantity
                          SizedBox(
                            width: 56,
                            child: TextFormField(
                              initialValue: item.quantity.toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 10)),
                              onChanged: (v) => setState(() {
                                item.quantity = int.tryParse(v) ?? 1;
                              }),
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                if (n == null || n <= 0) return '≥1';
                                if (item.product != null &&
                                    n > item.product!.stock) {
                                  return 'Max ${item.product!.stock}';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Unit price (read-only — from product)
                          SizedBox(
                            width: 80,
                            child: TextFormField(
                              initialValue:
                              item.unitPrice.toStringAsFixed(2),
                              keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: const InputDecoration(
                                  isDense: true,
                                  prefixText: '\$',
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 10)),
                              onChanged: (v) => setState(() {
                                item.unitPrice =
                                    double.tryParse(v) ?? 0;
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Subtotal
                          SizedBox(
                            width: 72,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                '\$${item.subtotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary),
                              ),
                            ),
                          ),

                          // Remove row
                          SizedBox(
                            width: 32,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                  Icons.remove_circle_outline,
                                  size: 18,
                                  color: AppTheme.error),
                              onPressed: _items.length > 1
                                  ? () => _removeItem(idx)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // Add item
                  TextButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Item',
                        style: TextStyle(fontSize: 13)),
                  ),

                  // Total
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text('Total: ',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                      Text(
                        '\$${_calculatedTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppTheme.success),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // ── Order Date ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _orderDate,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Order Date',
                      hintText: 'YYYY-MM-DD',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today,
                            size: 18),
                        onPressed: _pickDate,
                      ),
                    ),
                    onTap: _pickDate,
                  ),
                ),

                // ── Status ────────────────────────────────────────────
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration:
                  const InputDecoration(labelText: 'Status'),
                  items: ['COMPLETED', 'PENDING', 'CANCELLED']
                      .map((s) => DropdownMenuItem(
                      value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v!),
                ),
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
              child: CircularProgressIndicator(strokeWidth: 2))
              : Text(
              widget.existing != null ? 'Update' : 'Create'),
        ),
      ],
    );
  }

  Widget _warningBanner(String message) => Container(
    padding: const EdgeInsets.all(10),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.orange.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      border:
      Border.all(color: Colors.orange.withOpacity(0.3)),
    ),
    child: Row(children: [
      const Icon(Icons.warning_amber_outlined,
          size: 16, color: Colors.orange),
      const SizedBox(width: 8),
      Expanded(
        child: Text(message,
            style: const TextStyle(
                fontSize: 12, color: Colors.orange)),
      ),
    ]),
  );
}