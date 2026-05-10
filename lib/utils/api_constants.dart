class ApiConstants {
  static const String baseUrl = 'https://invenflow-backend.onrender.com/api';

  // Auth
  static const String login = '$baseUrl/auth/login';

  // Resources
  static const String products = '$baseUrl/products';
  static const String customers = '$baseUrl/customers';
  static const String suppliers = '$baseUrl/suppliers';
  static const String warehouses = '$baseUrl/warehouses';
  static const String inventory = '$baseUrl/inventory';
  static const String users = '$baseUrl/users';

  // Orders
  static const String purchaseOrders = '$baseUrl/orders/purchase';
  static const String salesOrders = '$baseUrl/orders/sales';

  // Stock
  static const String stockSummary = '$baseUrl/stock/summary';
  static const String stockTransactions = '$baseUrl/stock/transactions';
  static String stockMovements(int productId) =>
      '$baseUrl/stock/movements/$productId';

  // Payments
  static const String payments = '$baseUrl/payments';
  static const String purchasePayments = '$baseUrl/payments/purchase';
  static const String salesPayments = '$baseUrl/payments/sales';
}