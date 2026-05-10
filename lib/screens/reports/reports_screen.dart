import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>()
        ..fetchPurchaseOrders()
        ..fetchSalesOrders();
      context.read<ProductsProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();
    final products = context.watch<ProductsProvider>().products;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page title ──────────────────────────────────────────
          const Text('Reports',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Text('Overview › Reports',
              style: TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 16),

          // ── Tab bar ─────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                _TabItem(label: 'Purchase Report', index: 0, current: _tabIndex, onTap: (i) => setState(() => _tabIndex = i)),
                const SizedBox(width: 24),
                _TabItem(label: 'Sales Report', index: 1, current: _tabIndex, onTap: (i) => setState(() => _tabIndex = i)),
                const SizedBox(width: 24),
                _TabItem(label: 'Stock Report', index: 2, current: _tabIndex, onTap: (i) => setState(() => _tabIndex = i)),
                const SizedBox(width: 24),
                _TabItem(label: 'Profit & Loss', index: 3, current: _tabIndex, onTap: (i) => setState(() => _tabIndex = i)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Tab content ─────────────────────────────────────────
          if (_tabIndex == 0) _PurchaseReport(orders: orders)
          else if (_tabIndex == 1) _SalesReport(orders: orders)
          else if (_tabIndex == 2) _StockReport(products: products)
            else _ProfitLossReport(orders: orders, products: products),
        ],
      ),
    );
  }
}

// ─── Tab Item ─────────────────────────────────────────────────────────────────

class _TabItem extends StatelessWidget {
  final String label;
  final int index;
  final int current;
  final ValueChanged<int> onTap;

  const _TabItem({required this.label, required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(
            color: selected ? AppTheme.primary : Colors.transparent,
            width: 2,
          )),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                color: selected ? AppTheme.textPrimary : AppTheme.textSecondary)),
      ),
    );
  }
}

// ─── Shared Stat Row ──────────────────────────────────────────────────────────

class _StatRow extends StatelessWidget {
  final List<_StatItem> stats;
  const _StatRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: stats.map((s) => Expanded(child: _StatBlock(item: s))).toList(),
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  _StatItem(this.label, this.value, {this.subtitle, this.valueColor});
}

class _StatBlock extends StatelessWidget {
  final _StatItem item;
  const _StatBlock({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        Text(item.value,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: item.valueColor ?? AppTheme.textPrimary)),
        if (item.subtitle != null)
          Text(item.subtitle!,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}

// ─── Shared Table Container ───────────────────────────────────────────────────

class _TableCard extends StatelessWidget {
  final String title;
  final List<String> headers;
  final List<List<Widget>> rows;
  final List<int> flexes;

  const _TableCard({
    required this.title,
    required this.headers,
    required this.rows,
    required this.flexes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const Spacer(),
                OutlinedButton.icon(
                  icon: const Icon(Icons.download_outlined, size: 14),
                  label: const Text('Export CSV', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: List.generate(headers.length, (i) {
                final flex = flexes[i];
                final child = Text(headers[i],
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.5));
                return flex > 0
                    ? Expanded(flex: flex, child: child)
                    : SizedBox(width: 90, child: child);
              }),
            ),
          ),
          const Divider(height: 1),

          // Data rows
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No data available',
                  style: TextStyle(color: AppTheme.textSecondary))),
            )
          else
            ...rows.map((row) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  child: Row(
                    children: List.generate(row.length, (i) {
                      final flex = flexes[i];
                      return flex > 0
                          ? Expanded(flex: flex, child: row[i])
                          : SizedBox(width: 90, child: row[i]);
                    }),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade100),
              ],
            )),
        ],
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

Widget _statusBadge(String label) {
  Color color;
  switch (label.toUpperCase()) {
    case 'RECEIVED':
    case 'COMPLETED':
    case 'IN STOCK':
      color = AppTheme.success;
      break;
    case 'PENDING':
    case 'LOW STOCK':
      color = Colors.orange;
      break;
    case 'CANCELLED':
    case 'OUT OF STOCK':
      color = AppTheme.error;
      break;
    default:
      color = AppTheme.textSecondary;
  }
  final display = label[0].toUpperCase() + label.substring(1).toLowerCase();
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1), // ✅ Fixed: withValues instead of withOpacity
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(display,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );
}

Widget _categoryBadge(String cat) {
  Color color;
  switch (cat.toLowerCase()) {
    case 'electronics': color = const Color(0xFF3B82F6); break;
    case 'clothing':    color = const Color(0xFF8B5CF6); break;
    case 'furniture':   color = const Color(0xFF10B981); break;
    case 'food & beverage':
    case 'food':        color = const Color(0xFFF59E0B); break;
    default:            color = const Color(0xFF6B7280);
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1), // ✅ Fixed: withValues instead of withOpacity
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(cat,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
        overflow: TextOverflow.ellipsis),
  );
}

String _fmtDate(String? raw) {
  if (raw == null || raw.isEmpty) return 'N/A';
  try {
    final d = DateTime.parse(raw);
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  } catch (_) { return raw; }
}

// ─── Purchase Report ──────────────────────────────────────────────────────────

class _PurchaseReport extends StatelessWidget {
  final OrdersProvider orders;
  const _PurchaseReport({required this.orders});

  @override
  Widget build(BuildContext context) {
    final pos = orders.purchaseOrders;
    final total = pos.fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final totalUnits = pos.fold<int>(0, (s, o) =>
    s + o.items.fold<int>(0, (si, i) => si + i.quantity));
    final pending  = pos.where((o) => o.status == 'Pending').length;
    final received = pos.where((o) => o.status == 'Received').length;
    final avg = pos.isEmpty ? 0.0 : total / pos.length;

    final rows = <List<Widget>>[];
    for (int idx = 0; idx < pos.length; idx++) {
      final po  = pos[idx];
      final ref = 'PO-${DateTime.now().year}-${(idx + 1).toString().padLeft(3, '0')}';
      if (po.items.isEmpty) {
        rows.add([
          Text(ref, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Text(_fmtDate(po.orderDate), style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          Text(po.supplier, style: const TextStyle(fontSize: 13)),
          const Text('—', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const Text('—', style: TextStyle(fontSize: 13)),
          const Text('—', style: TextStyle(fontSize: 13)),
          Text('\$${(po.totalAmount ?? 0).toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          _statusBadge(po.status),
        ]);
      } else {
        for (final item in po.items) {
          rows.add([
            Text(ref, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            Text(_fmtDate(po.orderDate), style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            Text(po.supplier, style: const TextStyle(fontSize: 13)),
            Text(item.productName, style: const TextStyle(fontSize: 13)),
            Text('${item.quantity}', style: const TextStyle(fontSize: 13)),
            Text('\$${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
            Text('\$${(item.quantity * item.price).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            _statusBadge(po.status),
          ]);
        }
      }
    }

    return Column(
      children: [
        _StatRow(stats: [
          _StatItem('Total Purchases', '\$${total.toStringAsFixed(2)}',
              subtitle: '$received orders received', valueColor: AppTheme.primary),
          _StatItem('Total Units Purchased', '$totalUnits'),
          _StatItem('Avg Order Value', '\$${avg.toStringAsFixed(2)}'),
          _StatItem('Pending Orders', '$pending'),
        ]),
        _TableCard(
          title: 'Purchase Details',
          headers: const ['PO#', 'DATE', 'SUPPLIER', 'PRODUCT', 'QTY', 'UNIT COST', 'TOTAL', 'STATUS'],
          flexes: const [2, 2, 2, 3, 1, 2, 2, 0],
          rows: rows,
        ),
      ],
    );
  }
}

// ─── Sales Report ─────────────────────────────────────────────────────────────

class _SalesReport extends StatelessWidget {
  final OrdersProvider orders;
  const _SalesReport({required this.orders});

  @override
  Widget build(BuildContext context) {
    final sos = orders.salesOrders;
    final total = sos.fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final totalUnits = sos.fold<int>(0, (s, o) =>
    s + o.items.fold<int>(0, (si, i) => si + i.quantity));
    final pending   = sos.where((o) => o.status == 'PENDING').length;
    final completed = sos.where((o) => o.status == 'COMPLETED').length;
    final avg = sos.isEmpty ? 0.0 : total / sos.length;

    final rows = <List<Widget>>[];
    for (int idx = 0; idx < sos.length; idx++) {
      final so  = sos[idx];
      final ref = 'SO-${DateTime.now().year}-${(idx + 1).toString().padLeft(3, '0')}';
      if (so.items.isEmpty) {
        rows.add([
          Text(ref, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Text(_fmtDate(so.orderDate), style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          Text(so.customerName, style: const TextStyle(fontSize: 13)),
          const Text('—', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const Text('—', style: TextStyle(fontSize: 13)),
          const Text('—', style: TextStyle(fontSize: 13)),
          Text('\$${(so.totalAmount ?? 0).toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          _statusBadge(so.status),
        ]);
      } else {
        for (final item in so.items) {
          rows.add([
            Text(ref, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            Text(_fmtDate(so.orderDate), style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            Text(so.customerName, style: const TextStyle(fontSize: 13)),
            Text(item.productName, style: const TextStyle(fontSize: 13)),
            Text('${item.quantity}', style: const TextStyle(fontSize: 13)),
            Text('\$${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
            Text('\$${(item.quantity * item.price).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            _statusBadge(so.status),
          ]);
        }
      }
    }

    return Column(
      children: [
        _StatRow(stats: [
          _StatItem('Total Revenue', '\$${total.toStringAsFixed(2)}',
              subtitle: '$completed orders completed', valueColor: AppTheme.success),
          _StatItem('Units Sold', '$totalUnits'),
          _StatItem('Avg Order Value', '\$${avg.toStringAsFixed(2)}'),
          _StatItem('Pending Orders', '$pending'),
        ]),
        _TableCard(
          title: 'Sales Details',
          headers: const ['SO#', 'DATE', 'CUSTOMER', 'PRODUCT', 'QTY', 'UNIT PRICE', 'TOTAL', 'STATUS'],
          flexes: const [2, 2, 2, 3, 1, 2, 2, 0],
          rows: rows,
        ),
      ],
    );
  }
}

// ─── Stock Report ─────────────────────────────────────────────────────────────

class _StockReport extends StatelessWidget {
  final List<Product> products;
  const _StockReport({required this.products});

  @override
  Widget build(BuildContext context) {
    // ✅ Fixed: use costPrice & sellPrice directly (no more * 2 approximation)
    final costValue      = products.fold<double>(0, (s, p) => s + p.costPrice * p.stock);
    final sellValue      = products.fold<double>(0, (s, p) => s + p.sellPrice * p.stock);
    final potentialProfit = sellValue - costValue;

    final rows = products.map((p) {
      final value      = p.costPrice * p.stock;
      final isLow      = p.stock > 0 && p.stock <= p.reorderLevel;
      final isOut      = p.stock == 0;
      final statusLabel = isOut ? 'Out of Stock' : isLow ? 'Low Stock' : 'In Stock';

      return [
        Text(p.sku, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        _categoryBadge(p.category),
        Text('${p.stock}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Text('\$${p.costPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
        Text('\$${value.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        _statusBadge(statusLabel),
      ];
    }).toList();

    return Column(
      children: [
        _StatRow(stats: [
          _StatItem('Total Products', '${products.length}'),
          _StatItem('Cost Value', '\$${costValue.toStringAsFixed(2)}'),
          _StatItem('Sell Value', '\$${sellValue.toStringAsFixed(2)}'),
          _StatItem('Potential Profit', '\$${potentialProfit.toStringAsFixed(2)}'),
        ]),
        _TableCard(
          title: 'Stock Valuation',
          headers: const ['SKU', 'PRODUCT', 'CATEGORY', 'STOCK', 'AVG COST', 'TOTAL VALUE', 'STATUS'],
          flexes: const [1, 3, 2, 1, 2, 2, 0],
          rows: rows,
        ),
      ],
    );
  }
}

// ─── Profit & Loss Report ─────────────────────────────────────────────────────

class _ProfitLossReport extends StatelessWidget {
  final OrdersProvider orders;
  final List<Product> products;
  const _ProfitLossReport({required this.orders, required this.products});

  @override
  Widget build(BuildContext context) {
    final totalRevenue = orders.salesOrders
        .where((o) => o.status == 'COMPLETED')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));

    // COGS = sum of (qty sold * costPrice per product)
    double cogs = 0;
    for (final so in orders.salesOrders) {
      if (so.status != 'COMPLETED') continue;
      for (final item in so.items) {
        final prod = products.firstWhere(
              (p) => p.id == item.productId,
          orElse: () => Product(       // ✅ Fixed: costPrice & sellPrice (not price)
            name: '',
            sku: '',
            category: '',
            costPrice: 0,
            sellPrice: 0,
            stock: 0,
            reorderLevel: 0,
            status: '',
            supplier: '',
          ),
        );
        cogs += prod.costPrice * item.quantity; // ✅ Fixed: costPrice (not price)
      }
    }

    final grossProfit = totalRevenue - cogs;
    final margin = totalRevenue > 0
        ? ((grossProfit / totalRevenue) * 100).round()
        : 0;

    return Column(
      children: [
        // Stats
        Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total Revenue', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 4),
              Text('\$${totalRevenue.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.success)),
            ])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Cost of Goods Sold', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 4),
              Text('\$${cogs.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.error)),
            ])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Gross Profit', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 4),
              Text('\$${grossProfit.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Profit Margin', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 4),
              Text('$margin%',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ])),
          ]),
        ),

        // P&L Statement
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Profit & Loss Statement',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text('Based on completed transactions',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ]),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),

              // Header ✅ Fixed: const on individual widgets, not the list
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'DESCRIPTION',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Text(
                      'AMOUNT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Row 1: Revenue
              _PLRow('Total Sales Revenue',
                  '\$${totalRevenue.toStringAsFixed(2)}',
                  valueColor: AppTheme.success),

              // Row 2: COGS
              _PLRow('Less: Cost of Goods Sold',
                  '(\$${cogs.toStringAsFixed(2)})',
                  valueColor: AppTheme.error),

              // Row 3: Gross Profit (highlighted)
              Container(
                color: Colors.grey.shade50,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(children: [
                  const Expanded(child: Text('Gross Profit',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
                  Text('\$${grossProfit.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ]),
              ),
              const Divider(height: 1),

              // Margin footnote
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Text('Profit Margin: $margin%',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PLRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _PLRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(value, style: TextStyle(fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppTheme.textPrimary)),
        ]),
      ),
      Divider(height: 1, color: Colors.grey.shade100),
    ]);
  }
}