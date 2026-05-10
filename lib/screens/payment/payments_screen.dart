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

    // ── Purchase stats ──────────────────────────────────────────────
    final totalPurchase = prov.purchasePayments
        .fold<double>(0, (s, p) => s + p.amount);
    final pendingPurchase = orders.purchaseOrders
        .where((o) => o.status == 'Pending')
        .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));

    // ── Sales stats ─────────────────────────────────────────────────
    final totalSales =
    prov.salesPayments.fold<double>(0, (s, p) => s + p.amount);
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
                const Spacer(),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Record Payment'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10)),
                  onPressed: () => showDialog(
                      context: context,
                      builder: (_) => const _PaymentFormDialog()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Stat cards ──────────────────────────────────────────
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
                  ? prov.purchasePayments.length.toDouble()
                  : prov.salesPayments.length.toDouble(),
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
            _PurchaseTable(
                payments: prov.purchasePayments, orders: orders)
          else
            _SalesTable(
                payments: prov.salesPayments, orders: orders),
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
      {required this.label,
        required this.selected,
        required this.onTap});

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
            fontWeight:
            selected ? FontWeight.w700 : FontWeight.normal,
            color: selected
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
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

  const _PurchaseTable(
      {required this.payments, required this.orders});

  @override
  Widget build(BuildContext context) {
    // Build rows from purchase orders — use actual PO data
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
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),

          // Headers
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 10),
            child: Row(children: const [
              SizedBox(width: 120, child: Text('PO#', style: _hStyle)),
              Expanded(
                  flex: 3,
                  child: Text('SUPPLIER', style: _hStyle)),
              SizedBox(
                  width: 100,
                  child: Text('AMOUNT', style: _hStyle)),
              Expanded(
                  flex: 2,
                  child: Text('DATE', style: _hStyle)),
              Expanded(
                  flex: 2,
                  child: Text('METHOD', style: _hStyle)),
              SizedBox(
                  width: 80,
                  child: Text('STATUS', style: _hStyle)),
            ]),
          ),
          const Divider(height: 1),

          if (pos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No purchase orders found',
                      style: TextStyle(
                          color: AppTheme.textSecondary))),
            )
          else
            ...pos.map((po) {
              // Find matching payment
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
                col1: 'PO-${DateTime.now().year}-${po.id.toString().padLeft(3, '0')}',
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

  const _SalesTable(
      {required this.payments, required this.orders});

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
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),

          // Headers
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 10),
            child: Row(children: const [
              SizedBox(
                  width: 120, child: Text('SO#', style: _hStyle)),
              Expanded(
                  flex: 3,
                  child: Text('CUSTOMER', style: _hStyle)),
              SizedBox(
                  width: 100,
                  child: Text('AMOUNT', style: _hStyle)),
              Expanded(
                  flex: 2,
                  child: Text('DATE', style: _hStyle)),
              Expanded(
                  flex: 2,
                  child: Text('METHOD', style: _hStyle)),
              SizedBox(
                  width: 80,
                  child: Text('STATUS', style: _hStyle)),
            ]),
          ),
          const Divider(height: 1),

          if (sos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('No sales orders found',
                      style: TextStyle(
                          color: AppTheme.textSecondary))),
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
                col1: 'SO-${DateTime.now().year}-${so.id.toString().padLeft(3, '0')}',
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
  final String col1; // PO# or SO#
  final String col2; // Supplier or Customer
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
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 14),
          child: Row(children: [
            // Order ref
            SizedBox(
              width: 120,
              child: Text(col1,
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary)),
            ),
            // Counterparty
            Expanded(
              flex: 3,
              child: Text(col2,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis),
            ),
            // Amount
            SizedBox(
              width: 100,
              child: Text('\$${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
            // Date
            Expanded(
              flex: 2,
              child: Text(_formatDate(date),
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary)),
            ),
            // Method badge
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
                        fontSize: 11,
                        color: AppTheme.textSecondary),
                    overflow: TextOverflow.ellipsis),
              ),
            ),
            // Status badge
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
                      color: isPaid
                          ? AppTheme.success
                          : AppTheme.error),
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

// ─── Payment Form Dialog ──────────────────────────────────────────────────────

class _PaymentFormDialog extends StatefulWidget {
  const _PaymentFormDialog();

  @override
  State<_PaymentFormDialog> createState() => _PaymentFormDialogState();
}

class _PaymentFormDialogState extends State<_PaymentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'PURCHASE';
  String _method = 'CASH';
  PurchaseOrder? _selectedPO;
  SalesOrder? _selectedSO;
  final _amountCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_type == 'PURCHASE' && _selectedPO == null) {
      showAppSnackbar(context, 'Select a purchase order',
          isError: true);
      return;
    }
    if (_type == 'SALES' && _selectedSO == null) {
      showAppSnackbar(context, 'Select a sales order',
          isError: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final body = <String, dynamic>{
        'amount': double.parse(_amountCtrl.text.trim()),
        'method': _method,
        if (_type == 'PURCHASE' && _selectedPO != null)
          'purchaseOrderId': _selectedPO!.id,
        if (_type == 'SALES' && _selectedSO != null)
          'salesOrderId': _selectedSO!.id,
      };
      await context.read<PaymentsProvider>().addPayment(body);
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Payment recorded');
      }
    } catch (e) {
      if (mounted)
        showAppSnackbar(context, 'Error: $e', isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();

    return AlertDialog(
      title: const Text('Record Payment'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(
                      labelText: 'Payment Type'),
                  items: const [
                    DropdownMenuItem(
                        value: 'PURCHASE',
                        child: Text('Purchase Payment')),
                    DropdownMenuItem(
                        value: 'SALES',
                        child: Text('Sales Payment')),
                  ],
                  onChanged: (v) => setState(() {
                    _type = v!;
                    _selectedPO = null;
                    _selectedSO = null;
                  }),
                ),
              ),
              if (_type == 'PURCHASE')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<PurchaseOrder>(
                    value: _selectedPO,
                    decoration: const InputDecoration(
                        labelText: 'Purchase Order'),
                    isExpanded: true,
                    items: orders.purchaseOrders
                        .map((po) => DropdownMenuItem(
                      value: po,
                      child: Text(
                          'PO #${po.id} — ${po.supplier}',
                          overflow: TextOverflow.ellipsis,
                          style:
                          const TextStyle(fontSize: 13)),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedPO = v;
                      if (v?.totalAmount != null) {
                        _amountCtrl.text =
                            v!.totalAmount!.toStringAsFixed(2);
                      }
                    }),
                    validator: (_) => _selectedPO == null
                        ? 'Select an order'
                        : null,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<SalesOrder>(
                    value: _selectedSO,
                    decoration: const InputDecoration(
                        labelText: 'Sales Order'),
                    isExpanded: true,
                    items: orders.salesOrders
                        .map((so) => DropdownMenuItem(
                      value: so,
                      child: Text(
                          'SO #${so.id} — ${so.customerName}',
                          overflow: TextOverflow.ellipsis,
                          style:
                          const TextStyle(fontSize: 13)),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedSO = v;
                      if (v?.totalAmount != null) {
                        _amountCtrl.text =
                            v!.totalAmount!.toStringAsFixed(2);
                      }
                    }),
                    validator: (_) => _selectedSO == null
                        ? 'Select an order'
                        : null,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration:
                  const InputDecoration(labelText: 'Amount (\$)'),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n <= 0)
                      return 'Enter a valid amount';
                    return null;
                  },
                ),
              ),
              DropdownButtonFormField<String>(
                value: _method,
                decoration: const InputDecoration(
                    labelText: 'Payment Method'),
                items: const [
                  DropdownMenuItem(
                      value: 'CASH',
                      child: Row(children: [
                        Icon(Icons.payments_outlined, size: 16),
                        SizedBox(width: 8),
                        Text('Cash'),
                      ])),
                  DropdownMenuItem(
                      value: 'CARD',
                      child: Row(children: [
                        Icon(Icons.credit_card_outlined, size: 16),
                        SizedBox(width: 8),
                        Text('Card'),
                      ])),
                  DropdownMenuItem(
                      value: 'TRANSFER',
                      child: Row(children: [
                        Icon(Icons.account_balance_outlined,
                            size: 16),
                        SizedBox(width: 8),
                        Text('Bank Transfer'),
                      ])),
                ],
                onChanged: (v) => setState(() => _method = v!),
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
              : const Text('Record'),
        ),
      ],
    );
  }
}