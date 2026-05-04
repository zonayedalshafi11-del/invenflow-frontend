import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/new_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  String _statusFilter = 'All';
  StockSummary? _selectedProduct;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<StockProvider>();
      prov.fetchSummary();
      prov.fetchTransactions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StockProvider>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────
          const PageHeader(
            title: 'Stock Management',
            subtitle: 'Track stock levels, movements and transactions',
          ),
          const SizedBox(height: 16),

          // ── Summary cards ─────────────────────────────────────────
          if (prov.summary.isNotEmpty) _buildSummaryCards(prov.summary),
          const SizedBox(height: 16),

          // ── Tabs ──────────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primary,
            tabs: const [
              Tab(text: 'Stock Levels'),
              Tab(text: 'Transactions'),
              Tab(text: 'Movements'),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _StockLevelsTab(
                  summary: prov.summary,
                  isLoading: prov.isLoading,
                  search: _search,
                  statusFilter: _statusFilter,
                  onSearch: (v) => setState(() => _search = v),
                  onFilter: (v) => setState(() => _statusFilter = v),
                  onSelect: (s) {
                    setState(() => _selectedProduct = s);
                    context.read<StockProvider>().fetchMovements(s.id);
                    _tabController.animateTo(2);
                  },
                ),
                _TransactionsTab(
                  transactions: prov.transactions,
                  isLoading: prov.isLoading,
                ),
                _MovementsTab(
                  movements: prov.movements,
                  selectedProduct: _selectedProduct,
                  isLoading: prov.isLoading,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(List<StockSummary> summary) {
    final total = summary.length;
    final inStock = summary.where((s) => s.stockStatus == 'In Stock').length;
    final low = summary.where((s) => s.stockStatus == 'Low Stock').length;
    final out = summary.where((s) => s.stockStatus == 'Out of Stock').length;

    return Row(
      children: [
        _MiniCard('Total Products', '$total', AppTheme.primary,
            Icons.inventory_2_outlined),
        const SizedBox(width: 12),
        _MiniCard('In Stock', '$inStock', AppTheme.success,
            Icons.check_circle_outline),
        const SizedBox(width: 12),
        _MiniCard(
            'Low Stock', '$low', AppTheme.warning, Icons.warning_amber_rounded),
        const SizedBox(width: 12),
        _MiniCard('Out of Stock', '$out', AppTheme.error,
            Icons.remove_circle_outline),
      ],
    );
  }
}

// ─── Mini summary card ────────────────────────────────────────────────────────

class _MiniCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MiniCard(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: color)),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stock Levels Tab ─────────────────────────────────────────────────────────

class _StockLevelsTab extends StatelessWidget {
  final List<StockSummary> summary;
  final bool isLoading;
  final String search;
  final String statusFilter;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onFilter;
  final ValueChanged<StockSummary> onSelect;

  const _StockLevelsTab({
    required this.summary,
    required this.isLoading,
    required this.search,
    required this.statusFilter,
    required this.onSearch,
    required this.onFilter,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = summary.where((s) {
      final matchSearch = s.name.toLowerCase().contains(search.toLowerCase()) ||
          s.category.toLowerCase().contains(search.toLowerCase()) ||
          s.sku.toLowerCase().contains(search.toLowerCase());
      final matchStatus =
          statusFilter == 'All' || s.stockStatus == statusFilter;
      return matchSearch && matchStatus;
    }).toList();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppSearchBar(
                  hint: 'Search by product, SKU or category...',
                  onChanged: onSearch),
            ),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: statusFilter,
              items: ['All', 'In Stock', 'Low Stock', 'Out of Stock']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => onFilter(v!),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: isLoading
              ? const LoadingIndicator()
              : filtered.isEmpty
              ? const EmptyState(
              message: 'No stock records found',
              icon: Icons.inventory_outlined)
              : Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                    AppTheme.primary.withOpacity(0.05)),
                columns: const [
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('SKU')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Stock')),
                  DataColumn(label: Text('Reorder Level')),
                  DataColumn(label: Text('Supplier')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Movements')),
                ],
                rows: filtered.map((s) {
                  final statusColor = s.stockStatus == 'In Stock'
                      ? AppTheme.success
                      : s.stockStatus == 'Low Stock'
                      ? AppTheme.warning
                      : AppTheme.error;
                  return DataRow(cells: [
                    DataCell(Text(s.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600))),
                    DataCell(Text(s.sku)),
                    DataCell(Text(s.category)),
                    DataCell(Text('${s.currentStock}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: statusColor))),
                    DataCell(Text('${s.reorderLevel}')),
                    DataCell(Text(s.supplier,
                        overflow: TextOverflow.ellipsis)),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(s.stockStatus,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    )),
                    DataCell(TextButton(
                      onPressed: () => onSelect(s),
                      child: const Text('View',
                          style:
                          TextStyle(color: AppTheme.primary)),
                    )),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Transactions Tab ─────────────────────────────────────────────────────────

class _TransactionsTab extends StatelessWidget {
  final List<StockTransaction> transactions;
  final bool isLoading;

  const _TransactionsTab(
      {required this.transactions, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const LoadingIndicator();
    if (transactions.isEmpty) {
      return const EmptyState(
          message: 'No transactions yet', icon: Icons.swap_vert);
    }

    return Card(
      child: ListView.separated(
        itemCount: transactions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final tx = transactions[i];
          final isIn = tx.type == 'IN';
          return ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (isIn ? AppTheme.success : AppTheme.error)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isIn ? Icons.arrow_downward : Icons.arrow_upward,
                color: isIn ? AppTheme.success : AppTheme.error,
                size: 18,
              ),
            ),
            title: Text(tx.productName,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            subtitle: Text(
                '${tx.reference} • ${tx.counterparty} • ${tx.date}',
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
            trailing: Text(
              '${isIn ? '+' : '-'}${tx.quantity} units',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isIn ? AppTheme.success : AppTheme.error),
            ),
          );
        },
      ),
    );
  }
}

// ─── Movements Tab ────────────────────────────────────────────────────────────

class _MovementsTab extends StatelessWidget {
  final List<StockTransaction> movements;
  final StockSummary? selectedProduct;
  final bool isLoading;

  const _MovementsTab({
    required this.movements,
    required this.selectedProduct,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedProduct == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_outlined,
                size: 48, color: AppTheme.textSecondary),
            SizedBox(height: 12),
            Text('Select a product from Stock Levels → View',
                style:
                TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    if (isLoading) return const LoadingIndicator();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product info header
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selectedProduct!.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                          'SKU: ${selectedProduct!.sku} • ${selectedProduct!.category}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${selectedProduct!.currentStock}',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary)),
                    const Text('current stock',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: movements.isEmpty
              ? const EmptyState(
              message: 'No movements for this product',
              icon: Icons.swap_vert)
              : Card(
            child: ListView.separated(
              itemCount: movements.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final tx = movements[i];
                final isIn = tx.type == 'IN';
                return ListTile(
                  leading: Icon(
                    isIn ? Icons.add_circle : Icons.remove_circle,
                    color: isIn ? AppTheme.success : AppTheme.error,
                  ),
                  title: Text(
                      '${isIn ? 'Received from' : 'Sold to'} ${tx.counterparty}',
                      style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                      '${tx.reference} • ${tx.date}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary)),
                  trailing: Text(
                    '${isIn ? '+' : '-'}${tx.quantity}',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: isIn ? AppTheme.success : AppTheme.error),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}