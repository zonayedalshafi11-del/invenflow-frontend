import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/new_providers.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  int _tabIndex = 0; // 0 = Purchase Payments, 1 = Sales Receipts

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentsProvider>().fetchAll();
      context.read<OrdersProvider>().fetchPurchaseOrders();
      context.read<OrdersProvider>().fetchSalesOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PaymentsProvider>();
    final orders = context.watch<OrdersProvider>();

    // ── Purchase stats (derived from orders — same source as the table) ──
    final totalPurchase = orders.purchaseOrders
        .where((o) => o.status == 'Received')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final pendingPurchase = orders.purchaseOrders
        .where((o) => o.status == 'Pending')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));

    // ── Sales stats (derived from orders — same source as the table) ────
    final totalSales = orders.salesOrders
        .where((o) => o.status == 'COMPLETED')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
    final pendingSales = orders.salesOrders
        .where((o) => o.status == 'PENDING')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));

    final isPurchase = _tabIndex == 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page title ──────────────────────────────────────────
          const Text('Payments',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Text('Overview › Payments',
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
                _TabItem(
                  label: 'Purchase Payments',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 24),
                _TabItem(
                  label: 'Sales Receipts',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Stat cards (auto-update from providers) ─────────────
          Row(children: [
            _StatCard(
              label: isPurchase ? 'PAID TO SUPPLIERS' : 'REVENUE COLLECTED',
              value: isPurchase ? totalPurchase : totalSales,
              hasCircle: true,
            ),
            const SizedBox(width: 16),
            _StatCard(
              label: 'PENDING',
              value: isPurchase ? pendingPurchase : pendingSales,
              hasCircle: true,
            ),
            const SizedBox(width: 16),
            _StatCard(
              label: 'TRANSACTIONS',
              value: isPurchase
                  ? orders.purchaseOrders.length.toDouble()
                  : orders.salesOrders.length.toDouble(),
              isCount: true,
              hasCircle: false,
            ),
          ]),
          const SizedBox(height: 20),

          // ── Payment table ────────────────────────────────────────
          if (prov.isLoading)
            const Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(),
                ))
          else if (isPurchase)
            _PurchaseTable(payments: prov.purchasePayments, orders: orders)
          else
            _SalesTable(payments: prov.salesPayments, orders: orders),
        ],
      ),
    );
  }
}

// ─── Tab Item ─────────────────────────────────────────────────────────────────

class _TabItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabItem(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppTheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final bool isCount;
  final bool hasCircle;

  const _StatCard({
    required this.label,
    required this.value,
    this.isCount = false,
    this.hasCircle = false,
  });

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
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Text(
                  isCount
                      ? value.toInt().toString()
                      : '\$${value.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary),
                ),
              ],
            ),
            if (hasCircle)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Purchase Payment Table ───────────────────────────────────────────────────

class _PurchaseTable extends StatelessWidget {
  final List<PaymentRecord> payments;
  final OrdersProvider orders;

  const _PurchaseTable({required this.payments, required this.orders});

  @override
  Widget build(BuildContext context) {
    final pos = orders.purchaseOrders.reversed.toList();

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
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('Purchase Payment Records',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),

          // Headers
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(children: const [
              SizedBox(width: 120, child: Text('PO#', style: _hStyle)),
              Expanded(flex: 3, child: Text('SUPPLIER', style: _hStyle)),
              SizedBox(width: 100, child: Text('AMOUNT', style: _hStyle)),
              Expanded(flex: 2, child: Text('DATE', style: _hStyle)),
              Expanded(flex: 2, child: Text('METHOD', style: _hStyle)),
              SizedBox(width: 80, child: Text('STATUS', style: _hStyle)),
            ]),
          ),
          const Divider(height: 1),

          if (pos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No purchase orders found',
                      style: TextStyle(color: AppTheme.textSecondary))),
            )
          else
            ...pos.map((po) {
              final payment = payments.firstWhere(
                      (p) => p.purchaseOrderId == po.id,
                  orElse: () => PaymentRecord(
                      amount: po.totalAmount ?? 0,
                      method: 'CASH',
                      type: 'PURCHASE'));
              final isPaid = po.status == 'Received';
              final method = payment.method.isEmpty
                  ? 'Bank Transfer'
                  : _formatMethod(payment.method);

              return _TableRow(
                col1:
                'PO-${DateTime.now().year}-${po.id.toString().padLeft(3, '0')}',
                col2: po.supplier,
                amount: po.totalAmount ?? 0,
                date: po.orderDate ?? po.expectedDelivery ?? 'N/A',
                method: method,
                isPaid: isPaid,
              );
            }),
        ],
      ),
    );
  }

  String _formatMethod(String m) {
    switch (m.toUpperCase()) {
      case 'CASH':
        return 'Cash';
      case 'CARD':
        return 'Card';
      case 'TRANSFER':
        return 'Bank Transfer';
      default:
        return m;
    }
  }

  static const _hStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppTheme.textSecondary,
    letterSpacing: 0.5,
  );
}

// ─── Sales Receipt Table ──────────────────────────────────────────────────────

class _SalesTable extends StatelessWidget {
  final List<PaymentRecord> payments;
  final OrdersProvider orders;

  const _SalesTable({required this.payments, required this.orders});

  @override
  Widget build(BuildContext context) {
    final sos = orders.salesOrders.reversed.toList();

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
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('Sales Receipt Records',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),

          // Headers
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(children: const [
              SizedBox(width: 120, child: Text('SO#', style: _hStyle)),
              Expanded(flex: 3, child: Text('CUSTOMER', style: _hStyle)),
              SizedBox(width: 100, child: Text('AMOUNT', style: _hStyle)),
              Expanded(flex: 2, child: Text('DATE', style: _hStyle)),
              Expanded(flex: 2, child: Text('METHOD', style: _hStyle)),
              SizedBox(width: 80, child: Text('STATUS', style: _hStyle)),
            ]),
          ),
          const Divider(height: 1),

          if (sos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No sales orders found',
                      style: TextStyle(color: AppTheme.textSecondary))),
            )
          else
            ...sos.map((so) {
              final payment = payments.firstWhere(
                      (p) => p.salesOrderId == so.id,
                  orElse: () => PaymentRecord(
                      amount: so.totalAmount ?? 0,
                      method: 'CASH',
                      type: 'SALES'));
              final isPaid = so.status == 'COMPLETED';
              final method = payment.method.isEmpty
                  ? 'Cash'
                  : _formatMethod(payment.method);

              return _TableRow(
                col1:
                'SO-${DateTime.now().year}-${so.id.toString().padLeft(3, '0')}',
                col2: so.customerName,
                amount: so.totalAmount ?? 0,
                date: so.orderDate ?? 'N/A',
                method: method,
                isPaid: isPaid,
              );
            }),
        ],
      ),
    );
  }

  String _formatMethod(String m) {
    switch (m.toUpperCase()) {
      case 'CASH':
        return 'Cash';
      case 'CARD':
        return 'Card';
      case 'TRANSFER':
        return 'Bank Transfer';
      default:
        return m;
    }
  }

  static const _hStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppTheme.textSecondary,
    letterSpacing: 0.5,
  );
}

// ─── Shared Table Row ─────────────────────────────────────────────────────────

class _TableRow extends StatelessWidget {
  final String col1;
  final String col2;
  final double amount;
  final String date;
  final String method;
  final bool isPaid;

  const _TableRow({
    required this.col1,
    required this.col2,
    required this.amount,
    required this.date,
    required this.method,
    required this.isPaid,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(children: [
            SizedBox(
              width: 120,
              child: Text(col1,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
            ),
            Expanded(
              flex: 3,
              child: Text(col2,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis),
            ),
            SizedBox(
              width: 100,
              child: Text('\$${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            Expanded(
              flex: 2,
              child: Text(_formatDate(date),
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary)),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(method,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary),
                    overflow: TextOverflow.ellipsis),
              ),
            ),
            SizedBox(
              width: 80,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPaid
                      ? AppTheme.success.withOpacity(0.1)
                      : AppTheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isPaid ? 'Paid' : 'Unpaid',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isPaid ? AppTheme.success : AppTheme.error),
                ),
              ),
            ),
          ]),
        ),
        Divider(height: 1, color: Colors.grey.shade100),
      ],
    );
  }

  String _formatDate(String raw) {
    if (raw == 'N/A' || raw.isEmpty) return 'N/A';
    try {
      final d = DateTime.parse(raw);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) {
      return raw;
    }
  }
}
