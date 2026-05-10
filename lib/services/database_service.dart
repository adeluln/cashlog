// lib/services/database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../utils/app_theme.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        avatar_url TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Insert default user
    await db.insert('users', {
      'id': 'local_user_001',
      'name': 'Mathew White',
      'email': 'mathew@cashlog.app',
      'avatar_url': null,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Seed sample transactions
    await _seedSampleData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations
  }

  Future<void> _seedSampleData(Database db) async {
    final now = DateTime.now();
    final samples = [
      {
        'id': 'txn_001',
        'title': 'Gaji Bulanan',
        'amount': 8500000.0,
        'type': 'income',
        'category': 'Gaji',
        'date': DateTime(now.year, now.month, 1).toIso8601String(),
        'note': 'Gaji bulan ini',
        'is_synced': 0,
      },
      {
        'id': 'txn_002',
        'title': 'Makan Siang',
        'amount': 45000.0,
        'type': 'expense',
        'category': 'Makanan',
        'date': DateTime(now.year, now.month, 3).toIso8601String(),
        'note': null,
        'is_synced': 0,
      },
      {
        'id': 'txn_003',
        'title': 'Transportasi Ojol',
        'amount': 25000.0,
        'type': 'expense',
        'category': 'Transport',
        'date': DateTime(now.year, now.month, 4).toIso8601String(),
        'note': null,
        'is_synced': 0,
      },
      {
        'id': 'txn_004',
        'title': 'Freelance Project',
        'amount': 2000000.0,
        'type': 'income',
        'category': 'Freelance',
        'date': DateTime(now.year, now.month, 5).toIso8601String(),
        'note': 'Desain website',
        'is_synced': 0,
      },
      {
        'id': 'txn_005',
        'title': 'Tagihan Listrik',
        'amount': 350000.0,
        'type': 'expense',
        'category': 'Tagihan',
        'date': DateTime(now.year, now.month, 6).toIso8601String(),
        'note': null,
        'is_synced': 0,
      },
      {
        'id': 'txn_006',
        'title': 'Belanja Mingguan',
        'amount': 250000.0,
        'type': 'expense',
        'category': 'Belanja',
        'date': DateTime(now.year, now.month, 7).toIso8601String(),
        'note': null,
        'is_synced': 0,
      },
      {
        'id': 'txn_007',
        'title': 'Iuran Langganan Streaming',
        'amount': 54000.0,
        'type': 'expense',
        'category': 'Hiburan',
        'date': DateTime(now.year, now.month, 10).toIso8601String(),
        'note': null,
        'is_synced': 0,
      },
    ];

    for (final txn in samples) {
      await db.insert('transactions', txn);
    }
  }

  // -------------------- USER OPERATIONS --------------------

  Future<UserModel?> getUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<void> upsertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // -------------------- TRANSACTION OPERATIONS --------------------

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final result = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return result.map(TransactionModel.fromMap).toList();
  }

  Future<List<TransactionModel>> getTransactionsByMonth(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();
    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date DESC',
    );
    return result.map(TransactionModel.fromMap).toList();
  }

  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    await db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<MonthlySummary> getMonthlySummary(int year, int month) async {
    final transactions = await getTransactionsByMonth(year, month);
    double income = 0;
    double expense = 0;
    for (final t in transactions) {
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return MonthlySummary(
      year: year,
      month: month,
      totalIncome: income,
      totalExpense: expense,
    );
  }

  Future<double> getTotalBalance() async {
    final db = await database;
    final incomeResult = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'income'",
    );
    final expenseResult = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'expense'",
    );
    final income = (incomeResult.first['total'] as num?)?.toDouble() ?? 0.0;
    final expense = (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;
    return income - expense;
  }

  Future<List<CategorySummary>> getCategorySummary(int year, int month) async {
    final transactions = await getTransactionsByMonth(year, month);
    final Map<String, Map<String, dynamic>> grouped = {};

    for (final t in transactions) {
      final key = '${t.category}_${t.type.name}';
      if (!grouped.containsKey(key)) {
        grouped[key] = {
          'category': t.category,
          'type': t.type,
          'total': 0.0,
          'count': 0,
        };
      }
      grouped[key]!['total'] = (grouped[key]!['total'] as double) + t.amount;
      grouped[key]!['count'] = (grouped[key]!['count'] as int) + 1;
    }

    return grouped.values.map((v) => CategorySummary(
      category: v['category'],
      total: v['total'],
      count: v['count'],
      type: v['type'],
    )).toList();
  }

  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return result.map(TransactionModel.fromMap).toList();
  }

  Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      'transactions',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
