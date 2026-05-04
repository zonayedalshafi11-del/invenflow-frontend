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

class _PaymentsScreenState extends State<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentsProvider>().fetchAll();
      context.read<OrdersProvider>().fetchPurchaseOrders();
      context.read<OrdersProvider>().fetchSalesOrders();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PaymentsProvider>();

    final totalPurchase = prov.purchasePayments
        .fold<double>(0, (s, p) => s + p.amount);
    final totalSales = prov.salesPayments
        .fold<double>(0, (s, p) => s + p.amount);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payments',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    SizedBox(height: 2),
                    Text('Purchase & sales payment records',
                        style: TextStyle(
                            fontSize: 14, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Record Payment'),
                onPressed: () => showDialog(
                    context: context,
                    builder: (_) => const _PaymentFormDialog()),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Summary cards ─────────────────────────────────────────
          Row(
            children: [
              _SummaryCard(
                label: 'Purchase Payments',
                amount: totalPurchase,
                count: prov.purchasePayments.length,
                color: AppTheme.primary,
                icon: Icons.shopping_cart_outlined,
              ),
              const SizedBox(width: 12),
              _SummaryCard(
                label: 'Sales Payments',
                amount: totalSales,
                count: prov.salesPayments.length,
                color: AppTheme.success,
                icon: Icons.point_of_sale_outlined,
              ),
              const SizedBox(width: 12),
              _SummaryCard(
                label: 'Net Cash Flow',
                amount: totalSales - totalPurchase,
                count: prov.purchasePayments.length +
                    prov.salesPayments.length,
                color: (totalSales - totalPurchase) >= 0
                    ? AppTheme.success
                    : AppTheme.error,
                icon: Icons.account_balance_outlined,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Tabs ──────────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primary,
            tabs: [
              Tab(text: 'Purchase Payments (${prov.purchasePayments.length})'),
              Tab(text: 'Sales Payments (${prov.salesPayments.length})'),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : TabBarView(
              controller: _tabController,
              children: [
                _PaymentList(
                  payments: prov.purchasePayments,
                  type: 'PURCHASE',
                ),
                _PaymentList(
                  payments: prov.salesPayments,
                  type: 'SALES',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final int count;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${amount.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: color),
                    ),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis),
                    Text('$count records',
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary)),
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

// ─── Payment List ─────────────────────────────────────────────────────────────

class _PaymentList extends StatelessWidget {
  final List<PaymentRecord> payments;
  final String type;

  const _PaymentList({required this.payments, required this.type});

  Color _methodColor(String method) {
    switch (method.toUpperCase()) {
      case 'CASH':
        return AppTheme.success;
      case 'CARD':
        return AppTheme.primary;
      case 'TRANSFER':
        return AppTheme.secondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _methodIcon(String method) {
    switch (method.toUpperCase()) {
      case 'CASH':
        return Icons.payments_outlined;
      case 'CARD':
        return Icons.credit_card_outlined;
      case 'TRANSFER':
        return Icons.account_balance_outlined;
      default:
        return Icons.payment;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return EmptyState(
        message: 'No ${type.toLowerCase()} payments recorded',
        icon: Icons.receipt_long_outlined,
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
              AppTheme.primary.withOpacity(0.05)),
          columns: [
            const DataColumn(label: Text('ID')),
            if (type == 'PURCHASE')
              const DataColumn(label: Text('Supplier'))
            else
              const DataColumn(label: Text('Customer')),
            const DataColumn(label: Text('Products')),
            const DataColumn(label: Text('Amount')),
            const DataColumn(label: Text('Method')),
            const DataColumn(label: Text('Date')),
            const DataColumn(label: Text('Order Ref')),
            const DataColumn(label: Text('')),
          ],
          rows: payments.map((p) {
            final counterparty = type == 'PURCHASE'
                ? (p.supplier ?? 'N/A')
                : (p.customerName ?? 'N/A');
            final orderRef = type == 'PURCHASE'
                ? 'PO #${p.purchaseOrderId ?? '-'}'
                : 'SO #${p.salesOrderId ?? '-'}';

            return DataRow(cells: [
              DataCell(Text('#${p.id}',
                  style: const TextStyle(fontWeight: FontWeight.w600))),
              DataCell(Text(counterparty,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
              DataCell(
                Tooltip(
                  message: p.products.join(', '),
                  child: Text(
                    p.products.isEmpty
                        ? 'N/A'
                        : p.products.length == 1
                        ? p.products.first
                        : '${p.products.first} +${p.products.length - 1}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              DataCell(Text(
                '\$${p.amount.toStringAsFixed(2)}',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: type == 'PURCHASE'
                        ? AppTheme.primary
                        : AppTheme.success),
              )),
              DataCell(Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_methodIcon(p.method),
                      size: 14, color: _methodColor(p.method)),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: _methodColor(p.method).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(p.method,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _methodColor(p.method))),
                  ),
                ],
              )),
              DataCell(Text(
                p.paymentDate != null
                    ? p.paymentDate!.split('T').first
                    : 'N/A',
                style: const TextStyle(fontSize: 13),
              )),
              DataCell(Text(orderRef,
                  style: const TextStyle(
                      color: AppTheme.primary, fontSize: 12))),
              DataCell(IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 16, color: AppTheme.error),
                onPressed: () async {
                  final ok = await showConfirmDialog(context,
                      title: 'Delete Payment',
                      message: 'Delete this payment record?');
                  if (ok && context.mounted) {
                    await context
                        .read<PaymentsProvider>()
                        .deletePayment(p.id!, type);
                    showAppSnackbar(context, 'Payment deleted');
                  }
                },
              )),
            ]);
          }).toList(),
        ),
      ),
    );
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
      showAppSnackbar(context, 'Select a purchase order', isError: true);
      return;
    }
    if (_type == 'SALES' && _selectedSO == null) {
      showAppSnackbar(context, 'Select a sales order', isError: true);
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
      if (mounted) showAppSnackbar(context, 'Error: $e', isError: true);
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
              // ── Payment Type ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _type,
                  decoration:
                  const InputDecoration(labelText: 'Payment Type'),
                  items: const [
                    DropdownMenuItem(
                        value: 'PURCHASE', child: Text('Purchase Payment')),
                    DropdownMenuItem(
                        value: 'SALES', child: Text('Sales Payment')),
                  ],
                  onChanged: (v) => setState(() {
                    _type = v!;
                    _selectedPO = null;
                    _selectedSO = null;
                  }),
                ),
              ),

              // ── Order selector ────────────────────────────────────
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
                        'PO #${po.id} — ${po.supplier} (\$${(po.totalAmount ?? 0).toStringAsFixed(2)})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedPO = v;
                      if (v?.totalAmount != null) {
                        _amountCtrl.text =
                            v!.totalAmount!.toStringAsFixed(2);
                      }
                    }),
                    validator: (_) =>
                    _selectedPO == null ? 'Select an order' : null,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<SalesOrder>(
                    value: _selectedSO,
                    decoration:
                    const InputDecoration(labelText: 'Sales Order'),
                    isExpanded: true,
                    items: orders.salesOrders
                        .map((so) => DropdownMenuItem(
                      value: so,
                      child: Text(
                        'SO #${so.id} — ${so.customerName} (\$${(so.totalAmount ?? 0).toStringAsFixed(2)})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedSO = v;
                      if (v?.totalAmount != null) {
                        _amountCtrl.text =
                            v!.totalAmount!.toStringAsFixed(2);
                      }
                    }),
                    validator: (_) =>
                    _selectedSO == null ? 'Select an order' : null,
                  ),
                ),

              // ── Amount ────────────────────────────────────────────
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
                    if (n == null || n <= 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
              ),

              // ── Method ────────────────────────────────────────────
              DropdownButtonFormField<String>(
                value: _method,
                decoration:
                const InputDecoration(labelText: 'Payment Method'),
                items: const [
                  DropdownMenuItem(
                    value: 'CASH',
                    child: Row(children: [
                      Icon(Icons.payments_outlined, size: 16),
                      SizedBox(width: 8),
                      Text('Cash'),
                    ]),
                  ),
                  DropdownMenuItem(
                    value: 'CARD',
                    child: Row(children: [
                      Icon(Icons.credit_card_outlined, size: 16),
                      SizedBox(width: 8),
                      Text('Card'),
                    ]),
                  ),
                  DropdownMenuItem(
                    value: 'TRANSFER',
                    child: Row(children: [
                      Icon(Icons.account_balance_outlined, size: 16),
                      SizedBox(width: 8),
                      Text('Bank Transfer'),
                    ]),
                  ),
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