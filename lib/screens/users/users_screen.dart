import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<UsersProvider>().fetchUsers());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<UsersProvider>();
    final filtered = prov.users
        .where((u) =>
            u.name.toLowerCase().contains(_search.toLowerCase()) ||
            u.email.toLowerCase().contains(_search.toLowerCase()) ||
            u.role.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Users',
            subtitle: '${prov.users.length} total users',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add User'),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const _UserFormDialog()),
            ),
          ),
          const SizedBox(height: 20),
          AppSearchBar(
              hint: 'Search by name, email or role...',
              onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 16),
          Expanded(
            child: prov.isLoading
                ? const LoadingIndicator()
                : filtered.isEmpty
                    ? const EmptyState(
                        message: 'No users found',
                        icon: Icons.manage_accounts_outlined)
                    : Card(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, i) => _UserTile(user: filtered[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final User user;
  const _UserTile({required this.user});

  Color _roleColor() {
    switch (user.role) {
      case 'Admin':
        return AppTheme.primary;
      case 'Inventory Manager':
        return AppTheme.success;
      case 'Warehouse Staff':
        return AppTheme.secondary;
      case 'Accountant':
        return AppTheme.warning;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: _roleColor().withOpacity(0.15),
        child: Text(
          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
          style: TextStyle(color: _roleColor(), fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(user.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(user.email,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _roleColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(user.role,
                style: TextStyle(
                    color: _roleColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 10),
          StatusBadge(user.status),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppTheme.textSecondary),
            onSelected: (v) async {
              if (v == 'edit') {
                showDialog(
                    context: context,
                    builder: (_) => _UserFormDialog(existing: user));
              } else if (v == 'delete') {
                final ok = await showConfirmDialog(context,
                    title: 'Delete User',
                    message: 'Delete user "${user.name}"?');
                if (ok && context.mounted) {
                  final id = user.id;
                  if (id is int) {
                    await context.read<UsersProvider>().deleteUser(id);
                  }
                  showAppSnackbar(context, 'User deleted');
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

class _UserFormDialog extends StatefulWidget {
  final User? existing;
  const _UserFormDialog({this.existing});

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _email, _password;
  String _role = 'Inventory Manager';
  String _status = 'Active';
  bool _manageProducts = false;
  bool _manageOrders = false;
  bool _viewReports = false;
  bool _manageUsers = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _password = TextEditingController();
    _role = e?.role ?? 'Inventory Manager';
    _status = e?.status ?? 'Active';
    _manageProducts = e?.manageProducts ?? false;
    _manageOrders = e?.manageOrders ?? false;
    _viewReports = e?.viewReports ?? false;
    _manageUsers = e?.manageUsers ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final u = User(
        name: _name.text,
        email: _email.text,
        password: _password.text.isNotEmpty ? _password.text : null,
        role: _role,
        status: _status,
        manageProducts: _manageProducts,
        manageOrders: _manageOrders,
        viewReports: _viewReports,
        manageUsers: _manageUsers,
      );
      final prov = context.read<UsersProvider>();
      final id = widget.existing?.id;
      if (id is int) {
        await prov.updateUser(id, u);
      } else {
        await prov.addUser(u);
      }
      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(context, 'User saved');
      }
    } catch (e) {
      showAppSnackbar(context, 'Error: $e', isError: true);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing != null ? 'Edit User' : 'Add User'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _f(_name, 'Full Name'),
                _f(_email, 'Email'),
                _f(_password, 'Password',
                    hint: widget.existing != null
                        ? 'Leave blank to keep current'
                        : null),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(
                    value: _role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: ['Admin', 'Inventory Manager', 'Warehouse Staff', 'Accountant']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _role = v!),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: ['Active', 'Inactive']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _status = v!),
                  )),
                ]),
                const SizedBox(height: 16),
                const Text('Permissions',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                _perm('Manage Products', _manageProducts,
                    (v) => setState(() => _manageProducts = v)),
                _perm('Manage Orders', _manageOrders,
                    (v) => setState(() => _manageOrders = v)),
                _perm('View Reports', _viewReports,
                    (v) => setState(() => _viewReports = v)),
                _perm('Manage Users', _manageUsers,
                    (v) => setState(() => _manageUsers = v)),
              ],
            ),
          ),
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

  Widget _f(TextEditingController c, String label, {String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          obscureText: label == 'Password',
          decoration: InputDecoration(labelText: label, hintText: hint),
          validator: (v) {
            if (label == 'Password') return null;
            return v == null || v.isEmpty ? 'Required' : null;
          },
        ),
      );

  Widget _perm(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        dense: true,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsets.zero,
        activeColor: AppTheme.primary,
      );
}