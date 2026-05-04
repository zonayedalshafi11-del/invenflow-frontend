import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/api_constants.dart';

// ─── Products Provider ────────────────────────────────────────────────────────

class ProductsProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.products);
      _products = (data as List).map((j) => Product.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(Product p) async {
    final data = await ApiService.post(ApiConstants.products, p.toJson());
    _products.add(Product.fromJson(data));
    notifyListeners();
  }

  Future<void> updateProduct(int id, Product p) async {
    final data = await ApiService.put('${ApiConstants.products}/$id', p.toJson());
    final idx = _products.indexWhere((x) => x.id == id);
    if (idx != -1) _products[idx] = Product.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteProduct(int id) async {
    await ApiService.delete('${ApiConstants.products}/$id');
    _products.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Customers Provider ───────────────────────────────────────────────────────

class CustomersProvider extends ChangeNotifier {
  List<Customer> _customers = [];
  bool _isLoading = false;
  String? _error;

  List<Customer> get customers => _customers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustomers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.customers);
      _customers = (data as List).map((j) => Customer.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCustomer(Customer c) async {
    final data = await ApiService.post(ApiConstants.customers, c.toJson());
    _customers.add(Customer.fromJson(data));
    notifyListeners();
  }

  Future<void> updateCustomer(int id, Customer c) async {
    final data = await ApiService.put('${ApiConstants.customers}/$id', c.toJson());
    final idx = _customers.indexWhere((x) => x.id == id);
    if (idx != -1) _customers[idx] = Customer.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteCustomer(int id) async {
    await ApiService.delete('${ApiConstants.customers}/$id');
    _customers.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Suppliers Provider ───────────────────────────────────────────────────────

class SuppliersProvider extends ChangeNotifier {
  List<Supplier> _suppliers = [];
  bool _isLoading = false;
  String? _error;

  List<Supplier> get suppliers => _suppliers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSuppliers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.suppliers);
      _suppliers = (data as List).map((j) => Supplier.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSupplier(Supplier s) async {
    final data = await ApiService.post(ApiConstants.suppliers, s.toJson());
    _suppliers.add(Supplier.fromJson(data));
    notifyListeners();
  }

  Future<void> updateSupplier(int id, Supplier s) async {
    final data = await ApiService.put('${ApiConstants.suppliers}/$id', s.toJson());
    final idx = _suppliers.indexWhere((x) => x.id == id);
    if (idx != -1) _suppliers[idx] = Supplier.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteSupplier(int id) async {
    await ApiService.delete('${ApiConstants.suppliers}/$id');
    _suppliers.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Warehouses Provider ──────────────────────────────────────────────────────

class WarehousesProvider extends ChangeNotifier {
  List<Warehouse> _warehouses = [];
  bool _isLoading = false;
  String? _error;

  List<Warehouse> get warehouses => _warehouses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWarehouses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.warehouses);
      _warehouses = (data as List).map((j) => Warehouse.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addWarehouse(Warehouse w) async {
    final data = await ApiService.post(ApiConstants.warehouses, w.toJson());
    _warehouses.add(Warehouse.fromJson(data));
    notifyListeners();
  }

  Future<void> updateWarehouse(int id, Warehouse w) async {
    final data = await ApiService.put('${ApiConstants.warehouses}/$id', w.toJson());
    final idx = _warehouses.indexWhere((x) => x.id == id);
    if (idx != -1) _warehouses[idx] = Warehouse.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteWarehouse(int id) async {
    await ApiService.delete('${ApiConstants.warehouses}/$id');
    _warehouses.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Inventory Provider ───────────────────────────────────────────────────────

class InventoryProvider extends ChangeNotifier {
  List<Inventory> _inventory = [];
  bool _isLoading = false;
  String? _error;

  List<Inventory> get inventory => _inventory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchInventory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.inventory);
      _inventory = (data as List).map((j) => Inventory.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addInventory(Inventory inv) async {
    final data = await ApiService.post(ApiConstants.inventory, inv.toJson());
    _inventory.add(Inventory.fromJson(data));
    notifyListeners();
  }

  Future<void> updateInventory(int id, Inventory inv) async {
    final data = await ApiService.put('${ApiConstants.inventory}/$id', inv.toJson());
    final idx = _inventory.indexWhere((x) => x.id == id);
    if (idx != -1) _inventory[idx] = Inventory.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteInventory(int id) async {
    await ApiService.delete('${ApiConstants.inventory}/$id');
    _inventory.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Orders Provider ──────────────────────────────────────────────────────────

class OrdersProvider extends ChangeNotifier {
  List<PurchaseOrder> _purchaseOrders = [];
  List<SalesOrder> _salesOrders = [];
  bool _isLoading = false;
  String? _error;

  List<PurchaseOrder> get purchaseOrders => _purchaseOrders;
  List<SalesOrder> get salesOrders => _salesOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchPurchaseOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.purchaseOrders);
      _purchaseOrders = (data as List).map((j) => PurchaseOrder.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPurchaseOrder(PurchaseOrder o) async {
    final data = await ApiService.post(ApiConstants.purchaseOrders, o.toJson());
    _purchaseOrders.add(PurchaseOrder.fromJson(data));
    notifyListeners();
  }

  Future<void> updatePurchaseOrder(int id, PurchaseOrder o) async {
    final data = await ApiService.put('${ApiConstants.purchaseOrders}/$id', o.toJson());
    final idx = _purchaseOrders.indexWhere((x) => x.id == id);
    if (idx != -1) _purchaseOrders[idx] = PurchaseOrder.fromJson(data);
    notifyListeners();
  }

  Future<void> deletePurchaseOrder(int id) async {
    await ApiService.delete('${ApiConstants.purchaseOrders}/$id');
    _purchaseOrders.removeWhere((x) => x.id == id);
    notifyListeners();
  }

  Future<void> fetchSalesOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.salesOrders);
      _salesOrders = (data as List).map((j) => SalesOrder.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSalesOrder(SalesOrder o) async {
    final data = await ApiService.post(ApiConstants.salesOrders, o.toJson());
    _salesOrders.add(SalesOrder.fromJson(data));
    notifyListeners();
  }

  Future<void> updateSalesOrder(int id, SalesOrder o) async {
    final data = await ApiService.put('${ApiConstants.salesOrders}/$id', o.toJson());
    final idx = _salesOrders.indexWhere((x) => x.id == id);
    if (idx != -1) _salesOrders[idx] = SalesOrder.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteSalesOrder(int id) async {
    await ApiService.delete('${ApiConstants.salesOrders}/$id');
    _salesOrders.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}

// ─── Users Provider ───────────────────────────────────────────────────────────

class UsersProvider extends ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.users);
      _users = (data as List).map((j) => User.fromJson(j)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addUser(User u) async {
    final data = await ApiService.post(ApiConstants.users, u.toJson());
    _users.add(User.fromJson(data));
    notifyListeners();
  }

  Future<void> updateUser(int id, User u) async {
    final data = await ApiService.put('${ApiConstants.users}/$id', u.toJson());
    final idx = _users.indexWhere((x) => x.id == id);
    if (idx != -1) _users[idx] = User.fromJson(data);
    notifyListeners();
  }

  Future<void> deleteUser(int id) async {
    await ApiService.delete('${ApiConstants.users}/$id');
    _users.removeWhere((x) => x.id == id);
    notifyListeners();
  }
}