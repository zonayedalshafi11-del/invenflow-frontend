import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/new_providers.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().fetchSummary();
      context.read<StockProvider>().fetchTransactions();
      context.read<ProductsProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stockProv = context.watch<StockProvider>();
    final products = context.watch<ProductsProvider>().products;

    // ── Computed stats from products ────────────────────────────────
    final totalUnits = products.fold<int>(0, (s, p) => s + p.stock);
    final stockValue =
    products.fold<double>(0, (s, p) => s + p.price * p.stock);
    final lowStockCount =
        products.where((p) => p.stock > 0 && p.stock <= p.reorderLevel).length;
    final outOfStockCount =
        products.where((p) => p.stock == 0).length;

    // ── Filtered products for left panel ────────────────────────────
    final filtered = products.where((p) {
      return p.name.toLowerCase().contains(_search.toLowerCase()) ||
          p.sku.toLowerCase().contains(_search.toLowerCase()) ||
          p.category.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    final isMobile = MediaQuery.of(context).size.width < 900;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page title ──────────────────────────────────────────
          const Text('Stock',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Text('Overview › Stock',
              style:
              TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 20),

          // ── Stat cards ──────────────────────────────────────────
          Row(children: [
            _StatCard('TOTAL UNITS', '$totalUnits', null),
            const SizedBox(width: 16),
            _StatCard('STOCK VALUE',
                '\$${stockValue.toStringAsFixed(2)}', null),
            const SizedBox(width: 16),
            _StatCard('LOW STOCK', '$lowStockCount', AppTheme.warning),
            const SizedBox(width: 16),
            _StatCard(
                'OUT OF STOCK', '$outOfStockCount', AppTheme.error),
          ]),
          const SizedBox(height: 24),

          // ── Two panel layout ────────────────────────────────────
          if (isMobile) ...[
            _StockLevelsPanel(
                products: filtered,
                isLoading: stockProv.isLoading,
                search: _search,
                onSearch: (v) => setState(() => _search = v)),
            const SizedBox(height: 16),
            _StockMovementsPanel(
                transactions: stockProv.transactions),
          ] else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: _StockLevelsPanel(
                        products: filtered,
                        isLoading: stockProv.isLoading,
                        search: _search,
                        onSearch: (v) =>
                            setState(() => _search = v)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: _StockMovementsPanel(
                        transactions: stockProv.transactions),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _StatCard(this.title, this.value, this.valueColor);

  @override
  Widget build(BuildContext context) {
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
}

// ─── Stock Levels Panel ───────────────────────────────────────────────────────

class _StockLevelsPanel extends StatelessWidget {
  final List<Product> products;
  final bool isLoading;
  final String search;
  final ValueChanged<String> onSearch;

  const _StockLevelsPanel({
    required this.products,
    required this.isLoading,
    required this.search,
    required this.onSearch,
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
          // Panel header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Stock Levels',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      Text('Current quantity per product',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                // Search
                SizedBox(
                  width: 200,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      hintStyle: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary),
                      prefixIcon: const Icon(Icons.search,
                          size: 16, color: AppTheme.textSecondary),
                      isDense: true,
                      contentPadding:
                      const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                        BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                        BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    onChanged: onSearch,
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 8),
            child: Row(children: const [
              Expanded(
                  flex: 4,
                  child: Text('PRODUCT',
                      style: _hStyle)),
              Expanded(
                  flex: 2,
                  child: Text('CATEGORY',
                      style: _hStyle)),
              Expanded(
                  flex: 4,
                  child: Text('STOCK LEVEL',
                      style: _hStyle)),
              SizedBox(
                  width: 40,
                  child: Text('MIN', style: _hStyle)),
              SizedBox(
                  width: 80,
                  child: Text('STATUS', style: _hStyle)),
            ]),
          ),

          const Divider(height: 1),

          // Rows
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No products found',
                      style:
                      TextStyle(color: AppTheme.textSecondary))),
            )
          else
            ...products.map((p) => _StockRow(product: p)),
        ],
      ),
    );
  }

  static const _hStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppTheme.textSecondary,
    letterSpacing: 0.5,
  );
}

// ─── Stock Row ────────────────────────────────────────────────────────────────

class _StockRow extends StatelessWidget {
  final Product product;
  const _StockRow({required this.product});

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

  Color get _categoryColor {
    switch (product.category.toLowerCase()) {
      case 'electronics':
        return const Color(0xFF3B82F6);
      case 'clothing':
        return const Color(0xFF8B5CF6);
      case 'furniture':
        return const Color(0xFF10B981);
      case 'food & beverage':
      case 'food':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxStock =
    product.reorderLevel > 0 ? product.reorderLevel * 4 : 100;
    final fillRatio =
    (product.stock / maxStock).clamp(0.0, 1.0);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 12),
          child: Row(children: [
            // Product name + SKU
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                  Text(product.sku,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary)),
                ],
              ),
            ),
            // Category badge
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(product.category,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _categoryColor),
                    overflow: TextOverflow.ellipsis),
              ),
            ),
            // Progress bar + qty
            Expanded(
              flex: 4,
              child: Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: fillRatio,
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          _statusColor),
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
            // Min
            SizedBox(
              width: 40,
              child: Text('${product.reorderLevel}',
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary)),
            ),
            // Status badge
            SizedBox(
              width: 80,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_statusLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _statusColor)),
              ),
            ),
          ]),
        ),
        const Divider(height: 1, indent: 20, endIndent: 20),
      ],
    );
  }
}

// ─── Stock Movements Panel ────────────────────────────────────────────────────

class _StockMovementsPanel extends StatelessWidget {
  final List<StockTransaction> transactions;
  const _StockMovementsPanel({required this.transactions});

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
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Stock Movements',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                Text('Recent in/out transactions',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const Divider(),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No transactions yet',
                      style: TextStyle(
                          color: AppTheme.textSecondary))),
            )
          else
            ...transactions.take(12).map((tx) {
              final isOut = tx.type == 'OUT';
              final color =
              isOut ? AppTheme.error : AppTheme.success;
              final sign = isOut ? '-' : '+';

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(children: [
                      // Arrow icon
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isOut
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 16,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Product + reference
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(tx.productName,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis),
                            Text(
                              '${tx.reference} — ${tx.date}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Quantity
                      Text(
                        '$sign${tx.quantity}',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: color),
                      ),
                    ]),
                  ),
                  const Divider(
                      height: 1, indent: 16, endIndent: 16),
                ],
              );
            }),
        ],
      ),
    );
  }
}