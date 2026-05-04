// Add these two providers to your existing app_providers.dart file
// Also add StockProvider and PaymentsProvider to MultiProvider in main.dart

import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/api_constants.dart';

// ─── Stock Provider ───────────────────────────────────────────────────────────

class StockProvider extends ChangeNotifier {
  List<StockSummary> _summary = [];
  List<StockTransaction> _transactions = [];
  List<StockTransaction> _movements = [];
  bool _isLoading = false;
  String? _error;

  List<StockSummary> get summary => _summary;
  List<StockTransaction> get transactions => _transactions;
  List<StockTransaction> get movements => _movements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSummary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get(ApiConstants.stockSummary);
      _summary = (data as List)
          .map((j) => StockSummary.fromJson(j))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTransactions() async {
    try {
      final data = await ApiService.get(ApiConstants.stockTransactions);
      _transactions = (data as List)
          .map((j) => StockTransaction.fromJson(j))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchMovements(int productId) async {
    try {
      final data =
      await ApiService.get(ApiConstants.stockMovements(productId));
      _movements = (data as List)
          .map((j) => StockTransaction.fromJson(j))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}

// ─── Payments Provider ────────────────────────────────────────────────────────

class PaymentsProvider extends ChangeNotifier {
  List<PaymentRecord> _purchasePayments = [];
  List<PaymentRecord> _salesPayments = [];
  bool _isLoading = false;
  String? _error;

  List<PaymentRecord> get purchasePayments => _purchasePayments;
  List<PaymentRecord> get salesPayments => _salesPayments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final pp = await ApiService.get(ApiConstants.purchasePayments);
      _purchasePayments = (pp as List)
          .map((j) => PaymentRecord.fromJson(j))
          .toList();

      final sp = await ApiService.get(ApiConstants.salesPayments);
      _salesPayments = (sp as List)
          .map((j) => PaymentRecord.fromJson(j))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPayment(Map<String, dynamic> body) async {
    final data = await ApiService.post(ApiConstants.payments, body);
    final record = PaymentRecord.fromJson(data);
    if (record.type == 'PURCHASE') {
      _purchasePayments.add(record);
    } else {
      _salesPayments.add(record);
    }
    notifyListeners();
  }

  Future<void> deletePayment(int id, String type) async {
    await ApiService.delete('${ApiConstants.payments}/$id');
    if (type == 'PURCHASE') {
      _purchasePayments.removeWhere((p) => p.id == id);
    } else {
      _salesPayments.removeWhere((p) => p.id == id);
    }
    notifyListeners();
  }
}