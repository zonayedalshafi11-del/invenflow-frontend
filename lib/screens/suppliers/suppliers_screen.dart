import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<SuppliersProvider>().fetchSuppliers());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<SuppliersProvider>();
    final filtered = prov.suppliers
        .where((s) =>
            s.name.toLowerCase().contains(_search.toLowerCase()) ||
            s.contactEmail.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Suppliers',
            subtitle: '${prov.suppliers.length} total suppliers',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Supplier'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _SupplierFormDialog()),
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
                        message: 'No suppliers found',
                        icon: Icons.local_shipping_outlined)
                    : Card(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, i) =>
                              _SupplierTile(supplier: filtered[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _SupplierTile extends StatelessWidget {
  final Supplier supplier;
  const _SupplierTile({required this.supplier});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.secondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.local_shipping_outlined,
            color: AppTheme.secondary, size: 20),
      ),
      title: Text(supplier.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(supplier.contactEmail,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(supplier.phone,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) => _SupplierFormDialog(existing: supplier));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete Supplier',
                    message: 'Delete "${supplier.name}"?');
                if (ok && context.mounted) {
                  await context.read<SuppliersProvider>().deleteSupplier(supplier.id!);
                  showAppSnackbar(context, 'Supplier deleted');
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

class _SupplierFormDialog extends StatefulWidget {
  final Supplier? existing;
  const _SupplierFormDialog({this.existing});

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _email, _phone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _email = TextEditingController(text: e?.contactEmail ?? '');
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
      final s = Supplier(name: _name.text, contactEmail: _email.text, phone: _phone.text);
      final prov = context.read<SuppliersProvider>();
      if (widget.existing != null) {
        await prov.updateSupplier(widget.existing!.id!, s);
      } else {
        await prov.addSupplier(s);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Supplier saved');
      }
    } catch (e) {
      showAppSnackbar(context, 'Error: $e', isError: true);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.existing != null ? 'Edit Supplier' : 'Add Supplier'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _f(_name, 'Name'),
              _f(_email, 'Contact Email'),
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