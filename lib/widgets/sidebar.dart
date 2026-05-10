import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Container(
      width: 240,
      color: AppTheme.sidebarBg,
      child: Column(
        children: [
          // ── Logo ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.inventory,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text('InvenFlow',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 8),

          // ── Nav Items ────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _navItem(0, Icons.dashboard_outlined, 'Dashboard'),
                _navItem(1, Icons.inventory_2_outlined, 'Products'),
                _navItem(2, Icons.warehouse_outlined, 'Inventory'),
                _navItem(3, Icons.bar_chart_outlined, 'Stock'),
                const _SectionLabel('Orders'),
                _navItem(4, Icons.shopping_cart_outlined, 'Purchase Orders'),
                _navItem(5, Icons.point_of_sale_outlined, 'Sales Orders'),
                const _SectionLabel('Finance'),
                _navItem(6, Icons.payment_outlined, 'Payments'),
                _navItem(7, Icons.assessment_outlined, 'Reports'),  // NEW
                const _SectionLabel('People'),
                _navItem(8, Icons.people_outline, 'Customers'),
                _navItem(9, Icons.local_shipping_outlined, 'Suppliers'),
                const _SectionLabel('Settings'),
                _navItem(10, Icons.store_outlined, 'Warehouses'),
                _navItem(11, Icons.manage_accounts_outlined, 'Users'),
              ],
            ),
          ),

          // ── User info ────────────────────────────────────────────
          const Divider(color: Colors.white12, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.primary,
                  child: Text(
                    user?.name.isNotEmpty == true
                        ? user!.name[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'User',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                      Text(user?.role ?? '',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 11),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.logout,
                      size: 16, color: Colors.white.withOpacity(0.6)),
                  onPressed: () => context.read<AuthProvider>().logout(),
                  tooltip: 'Logout',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onItemSelected(index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(icon,
                    size: 18,
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.6)),
                const SizedBox(width: 10),
                Text(label,
                    style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.6),
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      child: Text(label.toUpperCase(),
          style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8)),
    );
  }
}