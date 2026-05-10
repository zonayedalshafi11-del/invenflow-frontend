import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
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
    final orders = context.watch<OrdersProvider>();
    final inventory = context.watch<InventoryProvider>().inventory;

    final totalPurchased = orders.purchaseOrders
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final totalSales = orders.salesOrders
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final stockValue = products.fold<double>(
        0, (s, p) => s + (p.price * p.stock));
    final totalUnits =
    inventory.fold<int>(0, (s, i) => s + i.totalQuantity);
    final lowStock =
    products.where((p) => p.stock <= p.reorderLevel).toList();

    final isMobile = MediaQuery.of(context).size.width < 700;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page title ──────────────────────────────────────────
          const Text('Dashboard',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Text('Overview › Dashboard',
              style: TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 20),

          // ── Stat cards ──────────────────────────────────────────
          _buildStatCards(
            isMobile: isMobile,
            products: products,
            lowStock: lowStock,
            totalPurchased: totalPurchased,
            purchaseOrders: orders.purchaseOrders.length,
            totalSales: totalSales,
            salesOrders: orders.salesOrders.length,
            stockValue: stockValue,
            totalUnits: totalUnits,
          ),
          const SizedBox(height: 20),

          // ── Chart + Low Stock ───────────────────────────────────
          if (isMobile) ...[
            _MonthlyOverviewCard(orders: orders),
            const SizedBox(height: 16),
            _LowStockCard(items: lowStock),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 3,
                    child: _MonthlyOverviewCard(orders: orders)),
                const SizedBox(width: 16),
                Expanded(
                    flex: 2,
                    child: _LowStockCard(items: lowStock)),
              ],
            ),
          const SizedBox(height: 20),

          // ── Recent Purchases + Recent Sales ─────────────────────
          if (isMobile) ...[
            _RecentPurchasesCard(orders: orders),
            const SizedBox(height: 16),
            _RecentSalesCard(orders: orders),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _RecentPurchasesCard(orders: orders)),
                const SizedBox(width: 16),
                Expanded(child: _RecentSalesCard(orders: orders)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatCards({
    required bool isMobile,
    required List products,
    required List lowStock,
    required double totalPurchased,
    required int purchaseOrders,
    required double totalSales,
    required int salesOrders,
    required double stockValue,
    required int totalUnits,
  }) {
    final cards = [
      _StatCard(
        title: 'TOTAL PRODUCTS',
        value: '${products.length}',
        subtitle: '↑ ${lowStock.length} low stock',
        subtitleColor: lowStock.isEmpty ? AppTheme.success : AppTheme.warning,
        icon: Icons.grid_view_rounded,
        iconBg: const Color(0xFFEEF2FF),
        iconColor: AppTheme.primary,
      ),
      _StatCard(
        title: 'TOTAL PURCHASED',
        value: '\$${totalPurchased.toStringAsFixed(2)}',
        subtitle: '↑ $purchaseOrders orders',
        subtitleColor: AppTheme.primary,
        icon: Icons.arrow_downward_rounded,
        iconBg: const Color(0xFFE8F5E9),
        iconColor: const Color(0xFF2E7D32),
      ),
      _StatCard(
        title: 'TOTAL SALES',
        value: '\$${totalSales.toStringAsFixed(2)}',
        subtitle: '↑ $salesOrders orders',
        subtitleColor: AppTheme.success,
        icon: Icons.arrow_upward_rounded,
        iconBg: const Color(0xFFFFF3E0),
        iconColor: Colors.orange,
      ),
      _StatCard(
        title: 'STOCK VALUE',
        value: '\$${stockValue.toStringAsFixed(2)}',
        subtitle: 'Total $totalUnits units',
        subtitleColor: AppTheme.textSecondary,
        icon: Icons.attach_money_rounded,
        iconBg: const Color(0xFFF3F4F6),
        iconColor: AppTheme.textSecondary,
      ),
    ];

    if (isMobile) {
      return Column(
        children: cards
            .map((c) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: c,
        ))
            .toList(),
      );
    }

    return Row(
      children: cards
          .map((c) => Expanded(
        child: Padding(
          padding: cards.indexOf(c) < cards.length - 1
              ? const EdgeInsets.only(right: 16)
              : EdgeInsets.zero,
          child: c,
        ),
      ))
          .toList(),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color subtitleColor;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.subtitleColor,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(fontSize: 12, color: subtitleColor)),
          ],
        ),
      ),
    );
  }
}

// ─── Monthly Overview Card (Bar Chart) ───────────────────────────────────────

class _MonthlyOverviewCard extends StatelessWidget {
  final OrdersProvider orders;
  const _MonthlyOverviewCard({required this.orders});

  @override
  Widget build(BuildContext context) {
    // Build monthly data for last 6 months
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final m = DateTime(now.year, now.month - 5 + i, 1);
      return m;
    });

    double _getMonthlyAmount(List items, DateTime month) {
      return items.fold(0.0, (sum, o) {
        final dateStr = o.orderDate ?? o.expectedDelivery ?? '';
        if (dateStr.isEmpty) return sum;
        try {
          final d = DateTime.parse(dateStr);
          if (d.year == month.year && d.month == month.month) {
            return sum + (o.totalAmount ?? 0.0);
          }
        } catch (_) {}
        return sum;
      });
    }

    final purchaseData = months
        .map((m) => _getMonthlyAmount(orders.purchaseOrders, m))
        .toList();
    final salesData = months
        .map((m) => _getMonthlyAmount(orders.salesOrders, m))
        .toList();

    final maxVal = [
      ...purchaseData,
      ...salesData,
      1.0
    ].reduce((a, b) => a > b ? a : b);

    final monthLabels = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Monthly Overview',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const Text('Purchase vs Sales — last 6 months',
                style: TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 20),

            // Bar chart
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(6, (i) {
                  final pHeight = maxVal > 0
                      ? (purchaseData[i] / maxVal) * 140
                      : 0.0;
                  final sHeight = maxVal > 0
                      ? (salesData[i] / maxVal) * 140
                      : 0.0;
                  final label =
                  monthLabels[(months[i].month - 1) % 12];

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            // Purchase bar
                            Container(
                              width: 12,
                              height: pHeight.clamp(2, 140),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E3A5F),
                                borderRadius:
                                BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 3),
                            // Sales bar
                            Container(
                              width: 12,
                              height: sHeight.clamp(2, 140),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E9E6B),
                                borderRadius:
                                BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(label,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),

            // Legend
            Row(
              children: [
                _legendDot(const Color(0xFF1E3A5F), 'Purchase'),
                const SizedBox(width: 16),
                _legendDot(const Color(0xFF2E9E6B), 'Sales'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppTheme.textSecondary)),
      ],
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
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Low Stock Alert',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const Text('Items needing restock',
                style: TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('All stock levels are healthy ✓',
                    style: TextStyle(
                        color: AppTheme.success, fontSize: 13)),
              )
            else
              ...items.take(6).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    // Warning icon
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: AppTheme.error),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(p.name,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1),
                          Text(
                              '${p.sku} — ${p.category}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary),
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.end,
                      children: [
                        Text('${p.stock} left',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.error)),
                        Text('Min: ${p.reorderLevel}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}

// ─── Recent Purchases Card ────────────────────────────────────────────────────

class _RecentPurchasesCard extends StatelessWidget {
  final OrdersProvider orders;
  const _RecentPurchasesCard({required this.orders});

  @override
  Widget build(BuildContext context) {
    final recent = orders.purchaseOrders.reversed.take(5).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Purchases',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const Text('Latest supplier orders',
                style: TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            if (recent.isEmpty)
              const EmptyState(message: 'No purchase orders yet')
            else ...[
              // Header
              const Row(children: [
                Expanded(
                    flex: 3,
                    child: Text('SUPPLIER',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                Expanded(
                    flex: 4,
                    child: Text('ITEMS',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                SizedBox(
                    width: 80,
                    child: Text('AMOUNT',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                SizedBox(width: 8),
                SizedBox(
                    width: 80,
                    child: Text('STATUS',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
              ]),
              const Divider(height: 16),
              ...recent.map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  Expanded(
                    flex: 3,
                    child: Text(o.supplier,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      o.items.isEmpty
                          ? 'No items'
                          : o.items
                          .map((i) =>
                      '${i.quantity} ${i.productName}')
                          .join(', '),
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      '\$${(o.totalAmount ?? 0).toStringAsFixed(2)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                      width: 80,
                      child: StatusBadge(o.status)),
                ]),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Recent Sales Card ────────────────────────────────────────────────────────

class _RecentSalesCard extends StatelessWidget {
  final OrdersProvider orders;
  const _RecentSalesCard({required this.orders});

  @override
  Widget build(BuildContext context) {
    final recent = orders.salesOrders.reversed.take(5).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Sales',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const Text('Latest customer orders',
                style: TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            if (recent.isEmpty)
              const EmptyState(message: 'No sales orders yet')
            else ...[
              // Header
              const Row(children: [
                Expanded(
                    flex: 3,
                    child: Text('CUSTOMER',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                Expanded(
                    flex: 4,
                    child: Text('ITEMS',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                SizedBox(
                    width: 80,
                    child: Text('AMOUNT',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
                SizedBox(width: 8),
                SizedBox(
                    width: 80,
                    child: Text('STATUS',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                            letterSpacing: 0.5))),
              ]),
              const Divider(height: 16),
              ...recent.map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  Expanded(
                    flex: 3,
                    child: Text(o.customerName,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      o.items.isEmpty
                          ? 'No items'
                          : o.items
                          .map((i) =>
                      '${i.quantity} ${i.productName}')
                          .join(', '),
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      '\$${(o.totalAmount ?? 0).toStringAsFixed(2)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                      width: 80,
                      child: StatusBadge(o.status)),
                ]),
              )),
            ],
          ],
        ),
      ),
    );
  }
}