// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transaction_model.dart';
import '../utils/app_theme.dart';

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;

  ApiResponse({required this.success, this.data, this.error});

  factory ApiResponse.ok(T data) => ApiResponse(success: true, data: data);
  factory ApiResponse.err(String error) => ApiResponse(success: false, error: error);
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String _baseUrl = AppConstants.baseUrl;
  final Duration _timeout = const Duration(seconds: 15);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-App-Version': '1.0.0',
      };

  // -------------------- TRANSACTIONS API --------------------

  /// Kirim semua transaksi ke server (backup cloud)
  Future<ApiResponse<bool>> syncTransactions(List<TransactionModel> transactions) async {
    try {
      final body = jsonEncode({
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'synced_at': DateTime.now().toIso8601String(),
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl/transactions/sync'),
            headers: _headers,
            body: body,
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse.ok(true);
      } else {
        final decoded = jsonDecode(response.body);
        return ApiResponse.err(decoded['message'] ?? 'Sync gagal');
      }
    } on Exception catch (e) {
      return ApiResponse.err('Koneksi gagal: ${e.toString()}');
    }
  }

  /// Ambil semua transaksi dari server
  Future<ApiResponse<List<TransactionModel>>> fetchTransactions() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/transactions'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> list = decoded['data'] ?? [];
        final transactions = list.map((j) => TransactionModel.fromJson(j)).toList();
        return ApiResponse.ok(transactions);
      } else {
        return ApiResponse.err('Gagal mengambil data transaksi');
      }
    } on Exception catch (e) {
      return ApiResponse.err('Koneksi gagal: ${e.toString()}');
    }
  }

  /// Kirim satu transaksi baru ke server
  Future<ApiResponse<TransactionModel>> postTransaction(TransactionModel transaction) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/transactions'),
            headers: _headers,
            body: jsonEncode(transaction.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return ApiResponse.ok(TransactionModel.fromJson(decoded['data']));
      } else {
        return ApiResponse.err('Gagal menyimpan transaksi ke server');
      }
    } on Exception catch (e) {
      return ApiResponse.err('Koneksi gagal: ${e.toString()}');
    }
  }

  /// Hapus transaksi dari server
  Future<ApiResponse<bool>> deleteTransaction(String id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/transactions/$id'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return ApiResponse.ok(true);
      } else {
        return ApiResponse.err('Gagal menghapus transaksi dari server');
      }
    } on Exception catch (e) {
      return ApiResponse.err('Koneksi gagal: ${e.toString()}');
    }
  }

  // -------------------- SUMMARY API --------------------

  /// Ambil ringkasan bulanan dari server
  Future<ApiResponse<Map<String, dynamic>>> fetchMonthlySummary(int year, int month) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/summary?year=$year&month=$month'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResponse.ok(decoded['data']);
      } else {
        return ApiResponse.err('Gagal mengambil ringkasan');
      }
    } on Exception catch (e) {
      return ApiResponse.err('Koneksi gagal: ${e.toString()}');
    }
  }

  // -------------------- HEALTH CHECK --------------------

  Future<bool> checkConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/health'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } on Exception {
      return false;
    }
  }
}
