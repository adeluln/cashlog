// lib/screens/home/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _autoSyncEnabled = false;
  bool _isCheckingServer = false;
  bool? _serverOnline;

  Future<void> _checkServer() async {
    setState(() {
      _isCheckingServer = true;
      _serverOnline = null;
    });
    final provider = context.read<TransactionProvider>();
    final online = await provider.checkServerStatus();
    if (mounted) {
      setState(() {
        _isCheckingServer = false;
        _serverOnline = online;
      });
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
          'Profil',
          style: GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary, fontSize: 22),
        ),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          final user = provider.user;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // User card
                _buildUserCard(user?.name ?? 'Pengguna', user?.email ?? ''),
                const SizedBox(height: 24),
                // Stats
                _buildStatsCard(provider),
                const SizedBox(height: 24),
                // Settings
                _buildSettingsSection(),
                const SizedBox(height: 24),
                // Server status
                _buildServerStatus(),
                const SizedBox(height: 40),
                // App info
                _buildAppInfo(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.balanceGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                style: GoogleFonts.dmSerifDisplay(
                  color: AppColors.background,
                  fontSize: 26,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.dmSerifDisplay(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.dmSans(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatsCard(TransactionProvider provider) {
    final summary = provider.currentSummary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistik Bulan Ini',
            style: GoogleFonts.dmSans(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                'Transaksi',
                provider.transactions.length.toString(),
                Icons.receipt_long_outlined,
              ),
              _buildStatItem(
                'Pemasukan',
                summary?.formattedIncome ?? 'Rp 0',
                Icons.arrow_downward_rounded,
                color: AppColors.income,
              ),
              _buildStatItem(
                'Pengeluaran',
                summary?.formattedExpense ?? 'Rp 0',
                Icons.arrow_upward_rounded,
                color: AppColors.expense,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {Color? color}) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color ?? AppColors.primary, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildToggleTile(
            icon: Icons.notifications_outlined,
            label: 'Notifikasi',
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          Divider(height: 1, color: AppColors.divider),
          _buildToggleTile(
            icon: Icons.sync,
            label: 'Sinkronisasi Otomatis',
            value: _autoSyncEnabled,
            onChanged: (v) => setState(() => _autoSyncEnabled = v),
          ),
          Divider(height: 1, color: AppColors.divider),
          _buildNavTile(
            icon: Icons.security_outlined,
            label: 'Keamanan & Privasi',
          ),
          Divider(height: 1, color: AppColors.divider),
          _buildNavTile(
            icon: Icons.help_outline,
            label: 'Bantuan & Dukungan',
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            inactiveThumbColor: AppColors.textMuted,
            inactiveTrackColor: AppColors.surfaceLight,
          ),
        ],
      ),
    );
  }

  Widget _buildNavTile({required IconData icon, required String label}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
        ],
      ),
    );
  }

  Widget _buildServerStatus() {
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
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _serverOnline == null
                  ? AppColors.surfaceLight
                  : (_serverOnline! ? AppColors.income : AppColors.expense).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.cloud_outlined,
              color: _serverOnline == null
                  ? AppColors.textMuted
                  : (_serverOnline! ? AppColors.income : AppColors.expense),
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Server REST API',
                  style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 13),
                ),
                Text(
                  _serverOnline == null
                      ? 'Belum dicek'
                      : (_serverOnline! ? 'Terhubung' : 'Tidak terhubung'),
                  style: GoogleFonts.dmSans(
                    color: _serverOnline == null
                        ? AppColors.textMuted
                        : (_serverOnline! ? AppColors.income : AppColors.expense),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _isCheckingServer ? null : _checkServer,
            child: _isCheckingServer
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : Text(
                    'Cek',
                    style: GoogleFonts.dmSans(color: AppColors.primary, fontSize: 13),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfo() {
    return Column(
      children: [
        Text(
          'CashLog',
          style: GoogleFonts.dmSerifDisplay(color: AppColors.textMuted, fontSize: 18),
        ),
        const SizedBox(height: 4),
        Text(
          'Versi 1.0.0',
          style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
