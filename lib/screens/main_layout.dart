import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';
import 'dashboard/dashboard_screen.dart';
import 'products/products_screen.dart';
import 'inventory/inventory_screen.dart';
import 'stock/stock_screen.dart';
import 'payment/payments_screen.dart';
import 'reports/reports_screen.dart';
import 'orders/purchase_orders_screen.dart';
import 'orders/sales_orders_screen.dart';
import 'customers/customers_screen.dart';
import 'suppliers/suppliers_screen.dart';
import 'warehouses/warehouses_screen.dart';
import 'users/users_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),       // 0
    const ProductsScreen(),        // 1
    const InventoryScreen(),       // 2
    const StockScreen(),           // 3
    const PurchaseOrdersScreen(),  // 4
    const SalesOrdersScreen(),     // 5
    const PaymentsScreen(),        // 6
    const ReportsScreen(),         // 7 — NEW
    const CustomersScreen(),       // 8
    const SuppliersScreen(),       // 9
    const WarehousesScreen(),      // 10
    const UsersScreen(),           // 11
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1100;

    return Scaffold(
      appBar: isMobile
          ? AppBar(
        title: const Text('InvenFlow',
            style: TextStyle(fontWeight: FontWeight.w700)),
      )
          : null,
      drawer: isMobile
          ? Drawer(
        width: 240,
        child: AppSidebar(
          selectedIndex: _selectedIndex,
          onItemSelected: (index) {
            setState(() => _selectedIndex = index);
            Navigator.pop(context);
          },
        ),
      )
          : null,
      body: Row(
        children: [
          if (!isMobile)
            AppSidebar(
              selectedIndex: _selectedIndex,
              onItemSelected: (index) =>
                  setState(() => _selectedIndex = index),
            ),
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC),
              child: _screens[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }
}