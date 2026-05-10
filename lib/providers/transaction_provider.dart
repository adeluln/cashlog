// lib/providers/transaction_provider.dart
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/api_service.dart';

enum SyncStatus { idle, syncing, success, error }

class TransactionProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final ApiService _api = ApiService();
  final _uuid = const Uuid();

  List<TransactionModel> _transactions = [];
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  SyncStatus _syncStatus = SyncStatus.idle;
  DateTime _selectedMonth = DateTime.now();
  MonthlySummary? _currentSummary;
  double _totalBalance = 0;

  // Getters
  List<TransactionModel> get transactions => _transactions;
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SyncStatus get syncStatus => _syncStatus;
  DateTime get selectedMonth => _selectedMonth;
  MonthlySummary? get currentSummary => _currentSummary;
  double get totalBalance => _totalBalance;

  List<TransactionModel> get incomeTransactions =>
      _transactions.where((t) => t.isIncome).toList();

  List<TransactionModel> get expenseTransactions =>
      _transactions.where((t) => !t.isIncome).toList();

  List<TransactionModel> get recentTransactions =>
      _transactions.take(5).toList();

  // Initialize provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _db.getUser();
      await _loadTransactions();
      await _loadBalance();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadTransactions() async {
    _transactions = await _db.getTransactionsByMonth(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    _currentSummary = await _db.getMonthlySummary(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    notifyListeners();
  }

  Future<void> _loadBalance() async {
    _totalBalance = await _db.getTotalBalance();
    notifyListeners();
  }

  Future<void> setSelectedMonth(DateTime month) async {
    _selectedMonth = month;
    await _loadTransactions();
  }

  // Add transaction (Stateful operation - saves locally first, then syncs)
  Future<bool> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String category,
    required DateTime date,
    String? note,
  }) async {
    try {
      final transaction = TransactionModel(
        id: _uuid.v4(),
        title: title,
        amount: amount,
        type: type,
        category: category,
        date: date,
        note: note,
        isSynced: false,
      );

      // Simpan ke database lokal dulu
      await _db.insertTransaction(transaction);

      // Reload data
      await _loadTransactions();
      await _loadBalance();

      // Coba sinkronisasi ke server (background)
      _syncTransactionToServer(transaction);

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete transaction
  Future<bool> deleteTransaction(String id) async {
    try {
      await _db.deleteTransaction(id);
      // Juga hapus dari server
      await _api.deleteTransaction(id);
      await _loadTransactions();
      await _loadBalance();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Sync semua data ke server (REST API - akses data eksternal)
  Future<void> syncToServer() async {
    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    try {
      final unsynced = await _db.getUnsyncedTransactions();
      if (unsynced.isEmpty) {
        _syncStatus = SyncStatus.success;
        notifyListeners();
        return;
      }

      final result = await _api.syncTransactions(unsynced);

      if (result.success) {
        // Mark semua sebagai sudah disync
        for (final t in unsynced) {
          await _db.markAsSynced(t.id);
        }
        _syncStatus = SyncStatus.success;
      } else {
        _syncStatus = SyncStatus.error;
        _errorMessage = result.error;
      }
    } catch (e) {
      _syncStatus = SyncStatus.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
      // Reset status setelah beberapa detik
      await Future.delayed(const Duration(seconds: 3));
      _syncStatus = SyncStatus.idle;
      notifyListeners();
    }
  }

  // Background sync satu transaksi
  Future<void> _syncTransactionToServer(TransactionModel transaction) async {
    try {
      final result = await _api.postTransaction(transaction);
      if (result.success) {
        await _db.markAsSynced(transaction.id);
      }
    } catch (_) {
      // Silent fail, akan disync nanti
    }
  }

  // Ambil data dari server dan merge ke lokal
  Future<void> fetchFromServer() async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _api.fetchTransactions();
      if (result.success && result.data != null) {
        for (final transaction in result.data!) {
          await _db.insertTransaction(transaction);
        }
        await _loadTransactions();
        await _loadBalance();
      } else {
        _errorMessage = result.error ?? 'Gagal mengambil data dari server';
      }
    } catch (e) {
      _errorMessage = 'Tidak dapat terhubung ke server';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<CategorySummary>> getCategorySummary() async {
    return await _db.getCategorySummary(
      _selectedMonth.year,
      _selectedMonth.month,
    );
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Check server connectivity
  Future<bool> checkServerStatus() async {
    return await _api.checkConnection();
  }
}
