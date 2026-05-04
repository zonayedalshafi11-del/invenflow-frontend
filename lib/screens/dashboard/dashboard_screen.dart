import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  void _loadAll() {
    context.read<ProductsProvider>().fetchProducts();
    context.read<CustomersProvider>().fetchCustomers();
    context.read<SuppliersProvider>().fetchSuppliers();
    context.read<OrdersProvider>()
      ..fetchSalesOrders()
      ..fetchPurchaseOrders();
    context.read<InventoryProvider>().fetchInventory();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products;
    final customers = context.watch<CustomersProvider>().customers;
    final suppliers = context.watch<SuppliersProvider>().suppliers;
    final orders = context.watch<OrdersProvider>();
    final inventory = context.watch<InventoryProvider>().inventory;

    final totalRevenue = orders.salesOrders
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final lowStock =
    products.where((p) => p.stock <= p.reorderLevel).toList();
    final totalInventory =
    inventory.fold<int>(0, (s, i) => s + i.totalQuantity);

    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;
    final isTablet = size.width >= 700 && size.width < 1100;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Dashboard',
            subtitle: 'Overview of your inventory operations',
          ),
          const SizedBox(height: 24),
          // ── Stats grid ───────────────────────────────────────────────
          GridView.count(
            crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 4),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isMobile ? 2.0 : 1.5,
            children: [
              StatCard(
                title: 'Total Products',
                value: products.length.toString(),
                icon: Icons.inventory_2_outlined,
                color: AppTheme.primary,
                subtitle: '${lowStock.length} low stock',
              ),
              StatCard(
                title: 'Total Revenue',
                value: '\$${totalRevenue.toStringAsFixed(0)}',
                icon: Icons.attach_money,
                color: AppTheme.success,
                subtitle: '${orders.salesOrders.length} sales orders',
              ),
              StatCard(
                title: 'Customers',
                value: customers.length.toString(),
                icon: Icons.people_outline,
                color: AppTheme.secondary,
                subtitle: 'Active accounts',
              ),
              StatCard(
                title: 'Inventory Units',
                value: totalInventory.toString(),
                icon: Icons.warehouse_outlined,
                color: AppTheme.warning,
                subtitle: '${suppliers.length} suppliers',
              ),
            ],
          ),
          const SizedBox(height: 24),
          // ── Panels ───────────────────────────────────────────────────
          if (isMobile) ...[
            _RecentOrdersCard(orders: orders),
            const SizedBox(height: 16),
            _LowStockCard(items: lowStock),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _RecentOrdersCard(orders: orders)),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _LowStockCard(items: lowStock)),
              ],
            ),
          const SizedBox(height: 16),
          // ── Quick stats ──────────────────────────────────────────────
          GridView.count(
            crossAxisCount: isMobile ? 1 : 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isMobile ? 3 : 2.2,
            children: [
              _QuickStatsCard(
                title: 'Purchase Orders',
                count: orders.purchaseOrders.length,
                pending: orders.purchaseOrders
                    .where((o) => o.status == 'Pending')
                    .length,
                icon: Icons.shopping_cart_outlined,
                color: AppTheme.primary,
              ),
              _QuickStatsCard(
                title: 'Suppliers',
                count: suppliers.length,
                pending: 0,
                icon: Icons.local_shipping_outlined,
                color: AppTheme.secondary,
              ),
              _QuickStatsCard(
                title: 'Warehouses',
                count: context
                    .watch<WarehousesProvider>()
                    .warehouses
                    .length,
                pending: 0,
                icon: Icons.store_outlined,
                color: AppTheme.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Recent Orders Card ───────────────────────────────────────────────────────

class _RecentOrdersCard extends StatelessWidget {
  final OrdersProvider orders;
  const _RecentOrdersCard({required this.orders});

  @override
  Widget build(BuildContext context) {
    final recent = orders.salesOrders.reversed.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Sales Orders',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            if (recent.isEmpty)
              const EmptyState(message: 'No sales orders yet')
            else
            // Use a ListView of rows instead of Table to avoid
            // the column-width wrapping issue
              Column(
                children: [
                  // Header row
                  Container(
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: AppTheme.divider))),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text('ID',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                        Expanded(
                          child: Text('Customer',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                        SizedBox(
                          width: 90,
                          child: Text('Amount',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                        SizedBox(width: 12),
                        SizedBox(
                          width: 90,
                          child: Text('Status',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  // Data rows
                  ...recent.map((o) => Padding(
                    padding:
                    const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        // ID
                        SizedBox(
                          width: 48,
                          child: Text('#${o.id}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary)),
                        ),
                        // Customer name — expands, clips overflow
                        Expanded(
                          child: Text(
                            o.customerName,
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                            maxLines: 1,
                          ),
                        ),
                        // Amount
                        SizedBox(
                          width: 90,
                          child: Text(
                            '\$${(o.totalAmount ?? 0).toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Status badge
                        SizedBox(
                          width: 90,
                          child: StatusBadge(o.status),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Low Stock Card ───────────────────────────────────────────────────────────

class _LowStockCard extends StatelessWidget {
  final List items;
  const _LowStockCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppTheme.warning, size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Low Stock Alert',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${items.length}',
                    style: const TextStyle(
                        color: AppTheme.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('All stock levels are healthy ✓',
                    style: TextStyle(
                        color: AppTheme.success, fontSize: 13)),
              )
            else
              ...items.take(6).map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.circle,
                        size: 6, color: AppTheme.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(p.name,
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1),
                    ),
                    const SizedBox(width: 8),
                    Text('${p.stock} left',
                        style: const TextStyle(
                            color: AppTheme.warning,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Stats Card ─────────────────────────────────────────────────────────

class _QuickStatsCard extends StatelessWidget {
  final String title;
  final int count;
  final int pending;
  final IconData icon;
  final Color color;

  const _QuickStatsCard({
    required this.title,
    required this.count,
    required this.pending,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$count',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary)),
                  Text(title,
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                  if (pending > 0)
                    Text('$pending pending',
                        style: const TextStyle(
                            color: AppTheme.warning, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}