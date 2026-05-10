// lib/models/transaction_model.dart
import 'package:intl/intl.dart';

enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String? note;
  final bool isSynced;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
    this.isSynced = false,
  });

  String get formattedAmount {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(amount);
  }

  String get formattedDate {
    return DateFormat('dd MMM yyyy').format(date);
  }

  String get formattedShortDate {
    return DateFormat('dd MMM').format(date);
  }

  bool get isIncome => type == TransactionType.income;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      category: map['category'],
      date: DateTime.parse(map['date']),
      note: map['note'],
      isSynced: map['is_synced'] == 1,
    );
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'].toString(),
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      category: json['category'],
      date: DateTime.parse(json['date']),
      note: json['note'],
      isSynced: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? note,
    bool? isSynced,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

class MonthlySummary {
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;

  MonthlySummary({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
  });

  double get balance => totalIncome - totalExpense;

  String get monthName => DateFormat('MMMM yyyy').format(DateTime(year, month));

  String get formattedBalance {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(balance);
  }

  String get formattedIncome {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(totalIncome);
  }

  String get formattedExpense {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(totalExpense);
  }
}

class CategorySummary {
  final String category;
  final double total;
  final int count;
  final TransactionType type;

  CategorySummary({
    required this.category,
    required this.total,
    required this.count,
    required this.type,
  });
}

// Category definitions
class TransactionCategories {
  static const List<String> incomeCategories = [
    'Gaji',
    'Freelance',
    'Investasi',
    'Bisnis',
    'Hadiah',
    'Lainnya',
  ];

  static const List<String> expenseCategories = [
    'Makanan',
    'Transport',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Kesehatan',
    'Pendidikan',
    'Lainnya',
  ];

  static String getCategoryIcon(String category) {
    const icons = {
      'Gaji': 'work',
      'Freelance': 'laptop',
      'Investasi': 'trending_up',
      'Bisnis': 'store',
      'Hadiah': 'card_giftcard',
      'Makanan': 'restaurant',
      'Transport': 'directions_car',
      'Belanja': 'shopping_bag',
      'Tagihan': 'receipt',
      'Hiburan': 'sports_esports',
      'Kesehatan': 'local_hospital',
      'Pendidikan': 'school',
      'Lainnya': 'more_horiz',
    };
    return icons[category] ?? 'more_horiz';
  }
}
