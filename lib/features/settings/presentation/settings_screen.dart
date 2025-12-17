import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:matrix_expense/l10n/app_localizations.dart';
import 'package:matrix_expense/core/providers/locale_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../subscription/presentation/subscription_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.watch(authRepositoryProvider).currentUser;
    final isProAsync = ref.watch(subscriptionControllerProvider);
    final isPro = isProAsync.value ?? false;
    final isSubscriptionLoading = isProAsync.isLoading;

    ref.listen(subscriptionControllerProvider, (previous, next) {
      if (next is AsyncError) {
        // Ignore cancellation errors
        if (next.error.toString().contains('FailureCode.Canceled')) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${next.error}')),
        );
      } else if (next is AsyncData && !next.isLoading) {
        final wasPro = previous?.value ?? false;
        final isNowPro = next.value ?? false;
        if (!wasPro && isNowPro) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.upgradeSuccess),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    });

    return settingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (settings) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // User Profile Card
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF12122A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Colors.cyanAccent, Colors.purpleAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyan.withOpacity(0.3),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '1', // Placeholder or level?
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser?.email ?? 'Guest',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.registrationDate(currentUser?.createdAt != null ? DateFormat('MMM d, yyyy').format(DateTime.parse(currentUser!.createdAt)) : 'N/A'),
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Edit Button
                    IconButton(
                      onPressed: () => context.push('/edit-profile'),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.cyan),
                        ),
                        child: const Icon(Icons.edit, size: 16, color: Colors.cyan),
                      ),
                    ),
                  ],
                ),
              ),

              // Subscription Card
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF12122A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.purple.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.subscriptionStatus,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, color: Colors.white, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                isPro ? l10n.premiumMember : l10n.freeUser,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: isSubscriptionLoading ? null : () {
                        if (isPro) {
                          ref.read(subscriptionControllerProvider.notifier).downgradeToFree();
                        } else {
                          ref.read(subscriptionControllerProvider.notifier).upgradeToPro();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPro ? Colors.redAccent : Colors.cyan,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: isSubscriptionLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            )
                          : Text(isPro ? l10n.downgradeMembership : l10n.upgradeMembership),
                    ),
                  ],
                ),
              ),

              // Settings List
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF12122A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    _buildSettingItem(
                      context,
                      icon: Icons.person,
                      title: l10n.editProfile,
                      subtitle: l10n.changeNickname,
                      trailing: const Icon(Icons.chevron_right, color: Colors.cyan),
                      onTap: () => context.push('/edit-profile'),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.language,
                      title: l10n.language,
                      subtitle: 'English / 中文',
                      trailing: DropdownButton<Locale>(
                        value: ref.watch(localeNotifierProvider),
                        dropdownColor: const Color(0xFF12122A),
                        style: const TextStyle(color: Colors.white),
                        underline: Container(),
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.cyan),
                        items: const [
                          DropdownMenuItem(
                            value: Locale('en'),
                            child: Text('English'),
                          ),
                          DropdownMenuItem(
                            value: Locale('zh'),
                            child: Text('中文'),
                          ),
                        ],
                        onChanged: (Locale? newLocale) {
                          if (newLocale != null) {
                            ref.read(localeNotifierProvider.notifier).setLocale(newLocale);
                            ref.read(settingsControllerProvider.notifier).setLanguage(newLocale.languageCode);
                          }
                        },
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.speed,
                      title: l10n.performanceMode,
                      subtitle: 'Visual Mode: Full Experience',
                      trailing: Switch(
                        value: settings.performanceMode,
                        onChanged: (v) => ref.read(settingsControllerProvider.notifier).togglePerformanceMode(v),
                        activeColor: Colors.white,
                        activeTrackColor: Colors.cyan,
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.notifications_active,
                      title: l10n.pushNotifications,
                      subtitle: 'Receive alerts and reports',
                      trailing: Switch(
                        value: settings.pushNotifications,
                        onChanged: (v) => ref.read(settingsControllerProvider.notifier).togglePushNotifications(v),
                        activeColor: Colors.white,
                        activeTrackColor: Colors.cyan,
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.mic,
                      title: l10n.voiceInput,
                      subtitle: 'Enable voice commands',
                      trailing: Switch(
                        value: settings.voiceInput,
                        onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleVoiceInput(v),
                        activeColor: Colors.white,
                        activeTrackColor: Colors.cyan,
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.cloud_upload,
                      title: l10n.autoBackup,
                      subtitle: 'Sync data to cloud',
                      trailing: Switch(
                        value: settings.autoBackup,
                        onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleAutoBackup(v),
                        activeColor: Colors.white,
                        activeTrackColor: Colors.cyan,
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.face,
                      title: l10n.biometrics,
                      subtitle: 'Unlock with FaceID/TouchID',
                      trailing: Switch(
                        value: settings.biometrics,
                        onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleBiometrics(v),
                        activeColor: Colors.white,
                        activeTrackColor: Colors.cyan,
                      ),
                    ),
                    _buildDivider(),
                    _buildSettingItem(
                      context,
                      icon: Icons.network_check,
                      title: '网络诊断',
                      subtitle: '检查网络连接和 API 状态',
                      trailing: const Icon(Icons.chevron_right, color: Colors.purpleAccent),
                      onTap: () {
                        // TODO: Implement Network Diagnostics
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Network Diagnostics coming soon...')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Logout Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: const Color(0xFF12122A),
                        title: Text(l10n.logoutTitle, style: const TextStyle(color: Colors.white)),
                        content: Text(l10n.logoutMessage, style: const TextStyle(color: Colors.grey)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(l10n.cancel),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              ref.read(authControllerProvider.notifier).signOut();
                            },
                            child: Text(l10n.confirmLogout, style: const TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
                    ),
                  ),
                  child: Text(
                    l10n.logout,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'Version 1.0.0 (Build 100)',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.cyan.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.cyan, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      trailing: trailing,
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.grey.withOpacity(0.1), height: 1);
  }
}
