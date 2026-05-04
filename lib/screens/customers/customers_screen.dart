import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CustomersProvider>().fetchCustomers());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CustomersProvider>();
    final filtered = prov.customers
        .where((c) =>
            c.name.toLowerCase().contains(_search.toLowerCase()) ||
            c.email.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Customers',
            subtitle: '${prov.customers.length} total customers',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Customer'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _CustomerFormDialog()),
            ),
          ),
          const SizedBox(height: 20),
          AppSearchBar(
              hint: 'Search by name or email...',
              onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 16),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : filtered.isEmpty
                    ? const EmptyState(
                        message: 'No customers found',
                        icon: Icons.people_outline)
                    : Card(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, i) =>
                              _CustomerTile(customer: filtered[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  final Customer customer;
  const _CustomerTile({required this.customer});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryLight,
        child: Text(customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
            style: const TextStyle(
                color: AppTheme.primary, fontWeight: FontWeight.w700)),
      ),
      title: Text(customer.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(customer.email,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(customer.phone,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) => _CustomerFormDialog(existing: customer));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete Customer',
                    message: 'Delete "${customer.name}"?');
                if (ok && context.mounted) {
                  await context
                      .read<CustomersProvider>()
                      .deleteCustomer(customer.id!);
                  showAppSnackbar(context, 'Customer deleted');
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: AppTheme.error))),
            ],
          ),
        ],
      ),
    );
  }
}

class _CustomerFormDialog extends StatefulWidget {
  final Customer? existing;
  const _CustomerFormDialog({this.existing});

  @override
  State<_CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<_CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _email, _phone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _phone = TextEditingController(text: e?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final c = Customer(name: _name.text, email: _email.text, phone: _phone.text);
      final prov = context.read<CustomersProvider>();
      if (widget.existing != null) {
        await prov.updateCustomer(widget.existing!.id!, c);
      } else {
        await prov.addCustomer(c);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Customer saved');
      }
    } catch (e) {
      showAppSnackbar(context, 'Error: $e', isError: true);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.existing != null ? 'Edit Customer' : 'Add Customer'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _f(_name, 'Name'),
              _f(_email, 'Email'),
              _f(_phone, 'Phone'),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.existing != null ? 'Update' : 'Add'),
          ),
        ],
      );

  Widget _f(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          decoration: InputDecoration(labelText: label),
          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
        ),
      );
}