// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/cashlog_widgets.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transaction_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().initialize().then((_) {
        if (mounted) _animController.forward();
      });
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return _buildLoadingSkeleton();
          }
          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: _buildBody(provider),
            ),
          );
        },
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildBody(TransactionProvider provider) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildAppBar(provider),
        SliverToBoxAdapter(child: _buildBalanceSection(provider)),
        SliverToBoxAdapter(child: _buildSummarySection(provider)),
        SliverToBoxAdapter(child: _buildMonthSelector(provider)),
        SliverToBoxAdapter(child: _buildRecentTransactions(provider)),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildAppBar(TransactionProvider provider) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      expandedHeight: 0,
      floating: true,
      snap: true,
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hai, ${provider.user?.name.split(' ').first ?? 'Pengguna'}',
                  style: GoogleFonts.dmSerifDisplay(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                  ),
                ),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()),
                  style: GoogleFonts.dmSans(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            _SyncButton(provider: provider),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSection(TransactionProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: BalanceCard(
        balance: provider.totalBalance,
        userName: provider.user?.name ?? 'CashLog User',
      ),
    );
  }

  Widget _buildSummarySection(TransactionProvider provider) {
    final summary = provider.currentSummary;
    if (summary == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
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
    );
  }

  Widget _buildMonthSelector(TransactionProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 16),
      child: Column(
        children: [
          const SectionHeader(title: 'Transaksi Terkini'),
          const SizedBox(height: 16),
          _MonthSelectorWidget(
            selectedMonth: provider.selectedMonth,
            onMonthChanged: (month) => provider.setSelectedMonth(month),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(TransactionProvider provider) {
    final transactions = provider.transactions;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          if (transactions.isEmpty)
            const EmptyState(
              message: 'Belum ada transaksi',
              subMessage: 'Tekan + untuk menambah transaksi baru',
            )
          else
            ...transactions.take(5).map((t) => TransactionTile(
                  transaction: t,
                  onDelete: () => provider.deleteTransaction(t.id),
                )),
          if (transactions.length > 5)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TransactionListScreen()),
              ),
              child: Text(
                'Lihat semua ${transactions.length} transaksi',
                style: GoogleFonts.dmSans(color: AppColors.primary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.goldGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x44E8C96E),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: AppColors.background, size: 28),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
      child: Column(
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 20),
          const TransactionShimmer(),
        ],
      ),
    );
  }
}

// =====================================================================
// STATEFUL WIDGET: Month Selector
// =====================================================================
class _MonthSelectorWidget extends StatefulWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;

  const _MonthSelectorWidget({
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  @override
  State<_MonthSelectorWidget> createState() => _MonthSelectorWidgetState();
}

class _MonthSelectorWidgetState extends State<_MonthSelectorWidget> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.selectedMonth;
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
    widget.onMonthChanged(_currentMonth);
  }

  void _nextMonth() {
    final now = DateTime.now();
    if (_currentMonth.year == now.year && _currentMonth.month == now.month) return;
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
    widget.onMonthChanged(_currentMonth);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _currentMonth.year == now.year && _currentMonth.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _prevMonth,
            icon: const Icon(Icons.chevron_left, color: AppColors.textSecondary),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Text(
            DateFormat('MMMM yyyy', 'id_ID').format(_currentMonth),
            style: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            onPressed: _isCurrentMonth ? null : _nextMonth,
            icon: Icon(
              Icons.chevron_right,
              color: _isCurrentMonth ? AppColors.textMuted : AppColors.textSecondary,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// STATEFUL WIDGET: Sync Button
// =====================================================================
class _SyncButton extends StatefulWidget {
  final TransactionProvider provider;

  const _SyncButton({required this.provider});

  @override
  State<_SyncButton> createState() => _SyncButtonState();
}

class _SyncButtonState extends State<_SyncButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.provider.syncStatus;

    if (status == SyncStatus.syncing) {
      _rotateController.repeat();
    } else {
      _rotateController.stop();
      _rotateController.reset();
    }

    return GestureDetector(
      onTap: () {
        if (status == SyncStatus.idle) {
          widget.provider.syncToServer();
        }
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: _buildIcon(status),
        ),
      ),
    );
  }

  Widget _buildIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.syncing:
        return RotationTransition(
          turns: _rotateController,
          child: const Icon(Icons.sync, color: AppColors.primary, size: 18),
        );
      case SyncStatus.success:
        return const Icon(Icons.cloud_done_outlined, color: AppColors.income, size: 18);
      case SyncStatus.error:
        return const Icon(Icons.cloud_off_outlined, color: AppColors.expense, size: 18);
      case SyncStatus.idle:
        return const Icon(Icons.cloud_upload_outlined, color: AppColors.textSecondary, size: 18);
    }
  }
}
