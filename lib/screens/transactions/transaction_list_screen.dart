// lib/screens/transactions/transaction_list_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/cashlog_widgets.dart';
import 'add_transaction_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  String _filter = 'Semua'; // Semua, Pemasukan, Pengeluaran
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> _applyFilter(List<TransactionModel> all) {
    List<TransactionModel> result = all;
    if (_filter == 'Pemasukan') {
      result = result.where((t) => t.isIncome).toList();
    } else if (_filter == 'Pengeluaran') {
      result = result.where((t) => !t.isIncome).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((t) =>
        t.title.toLowerCase().contains(q) ||
        t.category.toLowerCase().contains(q)
      ).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'Riwayat Transaksi',
          style: GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary, fontSize: 20),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 18),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
            ),
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          final filtered = _applyFilter(provider.transactions);
          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        message: _searchQuery.isNotEmpty
                            ? 'Tidak ada hasil untuk "$_searchQuery"'
                            : 'Tidak ada transaksi',
                        subMessage: 'Coba ubah filter atau tambahkan transaksi baru',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => TransactionTile(
                          transaction: filtered[index],
                          onDelete: () => provider.deleteTransaction(filtered[index].id),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari transaksi...',
          prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: ['Semua', 'Pemasukan', 'Pengeluaran'].map((f) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: CategoryChip(
            label: f,
            isSelected: _filter == f,
            onTap: () => setState(() => _filter = f),
          ),
        )).toList(),
      ),
    );
  }
}
