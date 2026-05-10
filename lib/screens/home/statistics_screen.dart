// lib/screens/home/statistics_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/cashlog_widgets.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CategorySummary> _categories = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final data = await context.read<TransactionProvider>().getCategorySummary();
    if (mounted) {
      setState(() => _categories = data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        automaticallyImplyLeading: false,
        title: Text(
          'Statistik',
          style: GoogleFonts.dmSerifDisplay(
            color: AppColors.textPrimary,
            fontSize: 22,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Ringkasan'),
            Tab(text: 'Kategori'),
          ],
        ),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildSummaryTab(provider),
              _buildCategoryTab(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryTab(TransactionProvider provider) {
    final summary = provider.currentSummary;

    if (summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildBalanceSummaryCard(summary),
          const SizedBox(height: 24),
          Text('Trend Pengeluaran', style: _sectionTitle),
          const SizedBox(height: 16),
          _buildBarChart(provider),
          const SizedBox(height: 24),
          Text('Status Keuangan', style: _sectionTitle),
          const SizedBox(height: 16),
          _buildHealthIndicator(summary),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(TransactionProvider provider) {
    final expenses =
        _categories.where((c) => c.type == TransactionType.expense).toList();

    final incomes =
        _categories.where((c) => c.type == TransactionType.income).toList();

    if (_categories.isEmpty) {
      return const EmptyState(message: 'Belum ada data kategori');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          if (expenses.isNotEmpty) ...[
            Text('Pengeluaran per Kategori', style: _sectionTitle),
            const SizedBox(height: 16),
            _buildPieChart(expenses, AppColors.expense),
            const SizedBox(height: 8),
            ...expenses.map((c) => _buildCategoryBar(c, expenses)),
          ],
          const SizedBox(height: 24),
          if (incomes.isNotEmpty) ...[
            Text('Pemasukan per Kategori', style: _sectionTitle),
            const SizedBox(height: 16),
            _buildPieChart(incomes, AppColors.income),
            const SizedBox(height: 8),
            ...incomes.map((c) => _buildCategoryBar(c, incomes)),
          ],
        ],
      ),
    );
  }

  Widget _buildBalanceSummaryCard(MonthlySummary summary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.balanceGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            summary.monthName,
            style: GoogleFonts.dmSans(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            summary.formattedBalance,
            style: GoogleFonts.dmSerifDisplay(
              color: AppColors.primary,
              fontSize: 32,
            ),
          ),
          Text(
            'Saldo Bulan Ini',
            style: GoogleFonts.dmSans(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SummaryTile(
                  label: 'Pemasukan',
                  amount: summary.totalIncome,
                  isIncome: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryTile(
                  label: 'Pengeluaran',
                  amount: summary.totalExpense,
                  isIncome: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(TransactionProvider provider) {
    final transactions = provider.transactions;

    final Map<int, double> weeklyExpense = {
      1: 0,
      2: 0,
      3: 0,
      4: 0,
    };

    for (final t in transactions.where((t) => !t.isIncome)) {
      final week = ((t.date.day - 1) ~/ 7) + 1;
      weeklyExpense[week] = (weeklyExpense[week] ?? 0) + t.amount;
    }

    final maxY = weeklyExpense.values.fold(
      0.0,
      (a, b) => a > b ? a : b,
    );

    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY > 0 ? maxY * 1.3 : 100,
          barGroups: weeklyExpense.entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                    ],
                  ),
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            show: true,
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  return Text(
                    'Mgg ${val.toInt()}',
                    style: GoogleFonts.dmSans(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildPieChart(List<CategorySummary> data, Color baseColor) {
    final total = data.fold(0.0, (sum, c) => sum + c.total);

    return SizedBox(
      height: 160,
      child: PieChart(
        PieChartData(
          sections: data.asMap().entries.map((e) {
            final pct = total > 0 ? (e.value.total / total * 100) : 0.0;

            final opacity = (0.3 + (e.key * 0.15)).clamp(0.3, 1.0).toDouble();

            return PieChartSectionData(
              value: e.value.total,
              title: '${pct.toStringAsFixed(0)}%',
              radius: 55,
              color: baseColor.withOpacity(opacity),
              titleStyle: GoogleFonts.dmSans(
                color: AppColors.textPrimary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 30,
        ),
      ),
    );
  }

  Widget _buildCategoryBar(
    CategorySummary cat,
    List<CategorySummary> all,
  ) {
    final total = all.fold(0.0, (sum, c) => sum + c.total);
    final pct = total > 0 ? cat.total / total : 0.0;

    final color = cat.type == TransactionType.income
        ? AppColors.income
        : AppColors.expense;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border.withOpacity(0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cat.category,
                style: GoogleFonts.dmSans(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
              Text(
                'Rp ${(cat.total / 1000).toStringAsFixed(0)}rb',
                style: GoogleFonts.dmSans(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthIndicator(MonthlySummary summary) {
    final ratio = summary.totalIncome > 0
        ? (summary.totalExpense / summary.totalIncome).clamp(0.0, 1.0)
        : 1.0;

    final isHealthy = ratio < 0.7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (isHealthy ? AppColors.income : AppColors.expense)
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isHealthy ? Icons.thumb_up_outlined : Icons.warning_outlined,
              color: isHealthy ? AppColors.income : AppColors.expense,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHealthy ? 'Keuangan Sehat' : 'Pengeluaran Tinggi',
                  style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isHealthy
                      ? 'Pengeluaran ${(ratio * 100).toStringAsFixed(0)}% dari pemasukan'
                      : 'Perhatikan pengeluaranmu bulan ini',
                  style: GoogleFonts.dmSans(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _sectionTitle {
    return GoogleFonts.dmSerifDisplay(
      color: AppColors.textPrimary,
      fontSize: 18,
    );
  }
}
