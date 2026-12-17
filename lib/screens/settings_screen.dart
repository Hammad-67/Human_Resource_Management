import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/supabase_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'forgot_password_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final employee = appState.employee;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Settings & Account'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Card
            InfoCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.teal,
                    child: Text(
                      employee.initials,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.name,
                          style: const TextStyle(
                              color: AppTheme.navy,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        Text(
                          '${employee.roleDisplay} • ${employee.id}',
                          style: const TextStyle(
                              color: AppTheme.mutedText, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          employee.email,
                          style: const TextStyle(
                              color: AppTheme.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cloud Backend Info
            const SectionTitle('Cloud Backend Status'),
            InfoCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_done_outlined,
                          color: AppTheme.successGreen, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        appState.isDemoMode
                            ? 'Demo mode (offline sample data)'
                            : 'Supabase PostgreSQL Connected',
                        style: const TextStyle(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Endpoint:',
                    style: TextStyle(color: AppTheme.mutedText, fontSize: 11),
                  ),
                  const Text(
                    SupabaseService.supabaseUrl,
                    style: TextStyle(
                        color: AppTheme.bodyText,
                        fontSize: 12,
                        fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.navy.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 16, color: AppTheme.navy),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Schema file `supabase_schema.sql` in project root contains all PostgreSQL tables, RLS security policies, and seed data for demo accounts.',
                            style: TextStyle(
                                color: AppTheme.bodyText, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Security & Credentials
            const SectionTitle('Security & Preferences'),
            InfoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_reset, color: AppTheme.teal),
                    title: const Text('Change Password',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        size: 14, color: AppTheme.mutedText),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.sync, color: AppTheme.blue),
                    title: const Text('Refresh Cloud Data',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        size: 14, color: AppTheme.mutedText),
                    onTap: () async {
                      await appState.loadUserData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(appState.isDemoMode
                                  ? 'Demo mode: sample data is not refreshed from the cloud.'
                                  : (appState.dbError == null
                                      ? 'Cloud data refreshed.'
                                      : 'Refresh finished with errors — see the banner above.'))),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out
            PrimaryButton(
              label: 'Sign Out',
              icon: Icons.logout,
              color: AppTheme.errorRed,
              onPressed: () async {
                await appState.logout();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
