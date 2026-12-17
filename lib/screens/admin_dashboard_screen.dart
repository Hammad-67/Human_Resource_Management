import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'create_announcement_screen.dart';
import 'create_employee_screen.dart';
import 'create_poll_screen.dart';
import 'manager_approvals_screen.dart';
import 'salary_upload_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final allEmployees = appState.allEmployees;
    final pendingLeaves = appState.teamLeaveApplications
        .where((l) => l.status == 'Pending')
        .length;
    final openCases = appState.openCasesCount;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('HR Administration Hub'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPI Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Staff Directory',
                    value: '${allEmployees.length}',
                    subtitle: 'Active employees',
                    icon: Icons.people_outline,
                    color: AppTheme.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Pending Leaves',
                    value: '$pendingLeaves',
                    subtitle: 'Requires action',
                    icon: Icons.pending_actions_outlined,
                    color: AppTheme.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Open Cases',
                    value: '$openCases',
                    subtitle: 'Tickets unresolved',
                    icon: Icons.confirmation_number_outlined,
                    color: AppTheme.errorRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Active Polls',
                    value: '${appState.polls.where((p) => p.isLive).length}',
                    subtitle: 'Company surveys',
                    icon: Icons.poll_outlined,
                    color: AppTheme.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Management Tools
            const SectionTitle('HR Management Operations'),
            _buildActionTile(
              context,
              title: 'Onboard New Employee',
              subtitle:
                  'Generate employee ID, department, role, and leave quotas',
              icon: Icons.person_add_outlined,
              color: AppTheme.teal,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const CreateEmployeeScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _buildActionTile(
              context,
              title: 'Upload / Generate Salary Slips',
              subtitle:
                  'Disburse monthly breakdown (Basic, allowances, taxes, EOBI)',
              icon: Icons.receipt_long_outlined,
              color: AppTheme.blue,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SalaryUploadScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _buildActionTile(
              context,
              title: 'Review All Leave Requests',
              subtitle: 'Company-wide leave applications and balance updates',
              icon: Icons.assignment_turned_in_outlined,
              color: AppTheme.orange,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const ManagerApprovalsScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _buildActionTile(
              context,
              title: 'Post Company Announcement',
              subtitle: 'Broadcast alerts and pinned memos to all mobile users',
              icon: Icons.campaign_outlined,
              color: AppTheme.navy,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const CreateAnnouncementScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _buildActionTile(
              context,
              title: 'Create Company Poll',
              subtitle:
                  'Publish real-time voting survey with customized options',
              icon: Icons.how_to_vote_outlined,
              color: AppTheme.purple,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreatePollScreen()),
                );
              },
            ),
            const SizedBox(height: 24),

            // Employee Directory Preview
            const SectionTitle('Registered Staff (Roster)'),
            if (allEmployees.isEmpty)
              const InfoCard(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No staff records loaded yet. Onboard an employee or refresh cloud data.',
                  style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allEmployees.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final emp = allEmployees[index];
                  return InfoCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              AppTheme.teal.withValues(alpha: 0.15),
                          child: Text(
                            emp.initials,
                            style: const TextStyle(
                                color: AppTheme.teal,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                emp.name,
                                style: const TextStyle(
                                  color: AppTheme.navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${emp.roleDisplay} • ${emp.department}',
                                style: const TextStyle(
                                    color: AppTheme.mutedText, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          emp.id,
                          style: const TextStyle(
                            color: AppTheme.teal,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return InfoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style:
                      const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InfoCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style:
                      const TextStyle(color: AppTheme.mutedText, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios,
              size: 14, color: AppTheme.mutedText),
        ],
      ),
    );
  }
}
