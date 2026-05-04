import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class WarehousesScreen extends StatefulWidget {
  const WarehousesScreen({super.key});

  @override
  State<WarehousesScreen> createState() => _WarehousesScreenState();
}

class _WarehousesScreenState extends State<WarehousesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<WarehousesProvider>().fetchWarehouses());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<WarehousesProvider>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Warehouses',
            subtitle: '${prov.warehouses.length} total warehouses',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Warehouse'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _WarehouseFormDialog()),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : prov.warehouses.isEmpty
                    ? const EmptyState(
                        message: 'No warehouses found',
                        icon: Icons.store_outlined)
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                        ),
                        itemCount: prov.warehouses.length,
                        itemBuilder: (ctx, i) =>
                            _WarehouseCard(warehouse: prov.warehouses[i]),
                      ),
          ),
        ],
      ),
    );
  }
}

class _WarehouseCard extends StatelessWidget {
  final Warehouse warehouse;
  const _WarehouseCard({required this.warehouse});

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
                color: AppTheme.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.store_outlined,
                  color: AppTheme.warning, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(warehouse.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(warehouse.location,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert,
                  size: 18, color: AppTheme.textSecondary),
              onSelected: (v) async {
                if (v == 'edit') {
                  showDialog(
                      context: context,
                      builder: (_) => _WarehouseFormDialog(existing: warehouse));
                } else if (v == 'delete') {
                  final ok = await showConfirmDialog(context,
                      title: 'Delete Warehouse',
                      message: 'Delete "${warehouse.name}"?');
                  if (ok && context.mounted) {
                    await context
                        .read<WarehousesProvider>()
                        .deleteWarehouse(warehouse.id!);
                    showAppSnackbar(context, 'Warehouse deleted');
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                    value: 'delete',
                    child:
                        Text('Delete', style: TextStyle(color: AppTheme.error))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WarehouseFormDialog extends StatefulWidget {
  final Warehouse? existing;
  const _WarehouseFormDialog({this.existing});

  @override
  State<_WarehouseFormDialog> createState() => _WarehouseFormDialogState();
}

class _WarehouseFormDialogState extends State<_WarehouseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _location;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _location = TextEditingController(text: e?.location ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final w = Warehouse(name: _name.text, location: _location.text);
      final prov = context.read<WarehousesProvider>();
      if (widget.existing != null) {
        await prov.updateWarehouse(widget.existing!.id!, w);
      } else {
        await prov.addWarehouse(w);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Warehouse saved');
      }
    } catch (e) {
      showAppSnackbar(context, 'Error: $e', isError: true);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title:
            Text(widget.existing != null ? 'Edit Warehouse' : 'Add Warehouse'),
        content: SizedBox(
          width: 360,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Warehouse Name'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: 'Location'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.existing != null ? 'Update' : 'Add'),
          ),
        ],
      );
}