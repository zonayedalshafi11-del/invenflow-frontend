// ─── User / Auth ──────────────────────────────────────────────────────────────

class UserPermissions {
  final bool manageProducts;
  final bool manageOrders;
  final bool viewReports;
  final bool manageUsers;

  UserPermissions({
    this.manageProducts = false,
    this.manageOrders = false,
    this.viewReports = false,
    this.manageUsers = false,
  });

  factory UserPermissions.fromJson(Map<String, dynamic> json) => UserPermissions(
    manageProducts: json['manageProducts'] ?? false,
    manageOrders: json['manageOrders'] ?? false,
    viewReports: json['viewReports'] ?? false,
    manageUsers: json['manageUsers'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'manageProducts': manageProducts,
    'manageOrders': manageOrders,
    'viewReports': viewReports,
    'manageUsers': manageUsers,
  };
}

class User {
  final dynamic id;
  final String name;
  final String email;
  final String? password;
  final String role;
  final String status;
  final String? lastLogin;
  final UserPermissions? permissions;
  final String? token;
  final bool? manageProducts;
  final bool? manageOrders;
  final bool? viewReports;
  final bool? manageUsers;

  User({
    this.id,
    required this.name,
    required this.email,
    this.password,
    required this.role,
    this.status = 'Active',
    this.lastLogin,
    this.permissions,
    this.token,
    this.manageProducts,
    this.manageOrders,
    this.viewReports,
    this.manageUsers,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    password: json['password'],
    role: json['role'] ?? '',
    status: json['status'] ?? 'Active',
    lastLogin: json['lastLogin'],
    permissions: json['permissions'] != null
        ? UserPermissions.fromJson(json['permissions'])
        : null,
    token: json['token'],
    manageProducts: json['manageProducts'],
    manageOrders: json['manageOrders'],
    viewReports: json['viewReports'],
    manageUsers: json['manageUsers'],
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    if (password != null) 'password': password,
    'role': role,
    'status': status,
    if (lastLogin != null) 'lastLogin': lastLogin,
    if (manageProducts != null) 'manageProducts': manageProducts,
    if (manageOrders != null) 'manageOrders': manageOrders,
    if (viewReports != null) 'viewReports': viewReports,
    if (manageUsers != null) 'manageUsers': manageUsers,
  };
}

// ─── Product ──────────────────────────────────────────────────────────────────
// ─── Replace only the Product class in your models.dart ──────────────────────
// The rest of models.dart stays the same

class Product {
  final int? id;
  final String name;
  final String sku;
  final String category;
  final double costPrice;   // was: price
  final double sellPrice;   // NEW separate sell price
  final int stock;
  final int reorderLevel;
  final String status;
  final String supplier;

  Product({
    this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.costPrice,
    required this.sellPrice,
    required this.stock,
    required this.reorderLevel,
    required this.status,
    required this.supplier,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'] ?? '',
    sku: json['sku'] ?? '',
    category: json['category'] ?? '',
    costPrice: (json['costPrice'] ?? 0).toDouble(),
    sellPrice: (json['sellPrice'] ?? 0).toDouble(),
    stock: json['stock'] ?? 0,
    reorderLevel: json['reorderLevel'] ?? 0,
    status: json['status'] ?? 'Active',
    supplier: json['supplier'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'sku': sku,
    'category': category,
    'costPrice': costPrice,
    'sellPrice': sellPrice,
    'stock': stock,
    'reorderLevel': reorderLevel,
    'status': status,
    'supplier': supplier,
  };

  // Keep a price getter for backward compatibility with dashboard/inventory screens
  double get price => sellPrice;

  Product copyWith({
    int? id,
    String? name,
    String? sku,
    String? category,
    double? costPrice,
    double? sellPrice,
    int? stock,
    int? reorderLevel,
    String? status,
    String? supplier,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        sku: sku ?? this.sku,
        category: category ?? this.category,
        costPrice: costPrice ?? this.costPrice,
        sellPrice: sellPrice ?? this.sellPrice,
        stock: stock ?? this.stock,
        reorderLevel: reorderLevel ?? this.reorderLevel,
        status: status ?? this.status,
        supplier: supplier ?? this.supplier,
      );
}

// ─── Customer ─────────────────────────────────────────────────────────────────

class Customer {
  final int? id;
  final String name;
  final String email;
  final String phone;

  Customer({this.id, required this.name, required this.email, required this.phone});

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'],
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    'phone': phone,
  };
}

// ─── Supplier ─────────────────────────────────────────────────────────────────

class Supplier {
  final int? id;
  final String name;
  final String contactEmail;
  final String phone;

  Supplier({this.id, required this.name, required this.contactEmail, required this.phone});

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: json['id'],
    name: json['name'] ?? '',
    contactEmail: json['contactEmail'] ?? '',
    phone: json['phone'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'contactEmail': contactEmail,
    'phone': phone,
  };
}

// ─── Warehouse ────────────────────────────────────────────────────────────────

class Warehouse {
  final int? id;
  final String name;
  final String location;

  Warehouse({this.id, required this.name, required this.location});

  factory Warehouse.fromJson(Map<String, dynamic> json) => Warehouse(
    id: json['id'],
    name: json['name'] ?? '',
    location: json['location'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'location': location,
  };
}

// ─── Inventory ────────────────────────────────────────────────────────────────

class Inventory {
  final int? id;
  final int? productId;
  final String productName;
  final int? warehouseId;
  final String warehouseName;
  final int totalQuantity;

  Inventory({
    this.id,
    this.productId,
    required this.productName,
    this.warehouseId,
    required this.warehouseName,
    required this.totalQuantity,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) => Inventory(
    id: json['id'],
    productId: json['productId'],
    productName: json['productName'] ?? '',
    warehouseId: json['warehouseId'],
    warehouseName: json['warehouseName'] ?? '',
    totalQuantity: json['totalQuantity'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (productId != null) 'productId': productId,
    'productName': productName,
    if (warehouseId != null) 'warehouseId': warehouseId,
    'warehouseName': warehouseName,
    'totalQuantity': totalQuantity,
  };
}

// ─── Orders ───────────────────────────────────────────────────────────────────

class OrderItem {
  final int? productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'] ?? '',
    quantity: json['quantity'] ?? 0,
    price: (json['price'] ?? 0).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    if (productId != null) 'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'price': price,
  };
}

class PurchaseOrder {
  final int? id;
  final String supplier;
  final String? orderDate;
  final String? expectedDelivery;
  final double? totalAmount;
  final String status;
  final String? invoiceAttachment;
  final List<OrderItem> items;

  PurchaseOrder({
    this.id,
    required this.supplier,
    this.orderDate,
    this.expectedDelivery,
    this.totalAmount,
    this.status = 'Pending',
    this.invoiceAttachment,
    this.items = const [],
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) => PurchaseOrder(
    id: json['id'],
    supplier: json['supplier'] ?? '',
    orderDate: json['orderDate'],
    expectedDelivery: json['expectedDelivery'],
    totalAmount: json['totalAmount'] != null
        ? (json['totalAmount']).toDouble()
        : null,
    status: json['status'] ?? 'Pending',
    invoiceAttachment: json['invoiceAttachment'],
    items: (json['items'] as List? ?? [])
        .map((i) => OrderItem.fromJson(i))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'supplier': supplier,
    if (orderDate != null) 'orderDate': orderDate,
    if (expectedDelivery != null) 'expectedDelivery': expectedDelivery,
    if (totalAmount != null) 'totalAmount': totalAmount,
    'status': status,
    if (invoiceAttachment != null) 'invoiceAttachment': invoiceAttachment,
    'items': items.map((i) => i.toJson()).toList(),
  };
}

class SalesOrder {
  final int? id;
  final String customerName;
  final String? orderDate;
  final double? totalAmount;
  final String status;
  final List<OrderItem> items;

  SalesOrder({
    this.id,
    required this.customerName,
    this.orderDate,
    this.totalAmount,
    this.status = 'COMPLETED',
    this.items = const [],
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) => SalesOrder(
    id: json['id'],
    customerName: json['customerName'] ?? '',
    orderDate: json['orderDate'],
    totalAmount: json['totalAmount'] != null
        ? (json['totalAmount']).toDouble()
        : null,
    status: json['status'] ?? 'COMPLETED',
    items: (json['items'] as List? ?? [])
        .map((i) => OrderItem.fromJson(i))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'customerName': customerName,
    if (orderDate != null) 'orderDate': orderDate,
    if (totalAmount != null) 'totalAmount': totalAmount,
    'status': status,
    'items': items.map((i) => i.toJson()).toList(),
  };
}

// ─── Stock ────────────────────────────────────────────────────────────────────

class StockSummary {
  final int id;
  final String name;
  final String sku;
  final String category;
  final int currentStock;
  final int reorderLevel;
  final String supplier;
  final String stockStatus; // In Stock / Low Stock / Out of Stock

  StockSummary({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.currentStock,
    required this.reorderLevel,
    required this.supplier,
    required this.stockStatus,
  });

  factory StockSummary.fromJson(Map<String, dynamic> json) => StockSummary(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    sku: json['sku'] ?? '',
    category: json['category'] ?? '',
    currentStock: json['currentStock'] ?? 0,
    reorderLevel: json['reorderLevel'] ?? 0,
    supplier: json['supplier'] ?? '',
    stockStatus: json['stockStatus'] ?? 'In Stock',
  );
}

class StockTransaction {
  final String type; // IN or OUT
  final int? productId;
  final String productName;
  final int quantity;
  final String reference; // PO #1 or SO #2
  final String counterparty; // supplier name or customer name
  final String date;

  StockTransaction({
    required this.type,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.reference,
    required this.counterparty,
    required this.date,
  });

  factory StockTransaction.fromJson(Map<String, dynamic> json) =>
      StockTransaction(
        type: json['type'] ?? 'IN',
        productId: json['productId'],
        productName: json['productName'] ?? '',
        quantity: json['quantity'] ?? 0,
        reference: json['reference'] ?? '',
        counterparty: json['counterparty'] ?? '',
        date: json['date'] ?? 'N/A',
      );
}

// ─── Payment ──────────────────────────────────────────────────────────────────

class PaymentRecord {
  final int? id;
  final double amount;
  final String method; // CASH, CARD, TRANSFER
  final String? paymentDate;
  final String type; // PURCHASE or SALES
  final int? purchaseOrderId;
  final int? salesOrderId;
  final String? supplier;
  final String? customerName;
  final List<String> products;

  PaymentRecord({
    this.id,
    required this.amount,
    required this.method,
    this.paymentDate,
    required this.type,
    this.purchaseOrderId,
    this.salesOrderId,
    this.supplier,
    this.customerName,
    this.products = const [],
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
    id: json['id'],
    amount: (json['amount'] ?? 0).toDouble(),
    method: json['method'] ?? 'CASH',
    paymentDate: json['paymentDate'],
    type: json['type'] ?? 'PURCHASE',
    purchaseOrderId: json['purchaseOrderId'],
    salesOrderId: json['salesOrderId'],
    supplier: json['supplier'],
    customerName: json['customerName'],
    products: (json['products'] as List? ?? [])
        .map((p) => p.toString())
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'amount': amount,
    'method': method,
    if (paymentDate != null) 'paymentDate': paymentDate,
    'type': type,
    if (purchaseOrderId != null) 'purchaseOrderId': purchaseOrderId,
    if (salesOrderId != null) 'salesOrderId': salesOrderId,
  };
}