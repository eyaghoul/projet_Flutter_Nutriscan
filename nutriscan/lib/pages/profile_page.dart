import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import '../core/app_theme.dart';
import '../provider/user_provider.dart';
import '../provider/auth_provider.dart';
import '../provider/scan_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final user = ref.read(userProvider);
    if (user.userId != null) {
      ref.read(scanProvider(user.userId!).notifier).loadScans();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    if (user.userId == null) {
      return Scaffold(
        backgroundColor: AppTheme.beigeBg,
        body: const Center(child: Text("Not logged in")),
      );
    }

    final scanState = ref.watch(scanProvider(user.userId!));

    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.primaryGreen, AppTheme.pastelGreen]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: const Icon(Iconsax.user, color: Colors.white, size: 35),
                    ),
                    const SizedBox(height: 12),
                    Text(user.name ?? 'User', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(user.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _buildStat('${scanState.totalScans}', 'Scans', Iconsax.scan)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStat('${scanState.healthyScans}', 'Healthy', Iconsax.shield_tick)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStat('${scanState.healthScore.toStringAsFixed(0)}%', 'Score', Iconsax.chart)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildStat('${scanState.scanStreak}', 'Streak', Iconsax.star)),
                ],
              ),
              const SizedBox(height: 24),
              _buildMenuItem('View History', Iconsax.clock, () => context.push('/scan-history')),
              _buildMenuItem('Health Tips', Iconsax.lamp, () => context.push('/health-tips')),
              _buildMenuItem('Health Info', Iconsax.info_circle, () => context.push('/health-info')),
               
              const SizedBox(height: 16),
              _buildLogoutButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 24),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        trailing: const Icon(Iconsax.arrow_right_3, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppTheme.dangerRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: const Icon(Iconsax.logout, color: AppTheme.dangerRed),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.dangerRed, fontSize: 14)),
        onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Logout?'),
              content: const Text('Are you sure?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ref.read(userProvider.notifier).logout();
                    ref.read(authProvider.notifier).logout();
                    context.go('/');
                  },
                  child: const Text('Logout', style: TextStyle(color: AppTheme.dangerRed)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}