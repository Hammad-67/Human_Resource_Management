import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'admin_dashboard_screen.dart';
import 'cases_screen.dart';
import 'manager_approvals_screen.dart';
import 'outdoor_screen.dart';
import 'polls_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final employee = appState.employee;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'More Services',
            subtitle: 'Company tools and employee workspace',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User summary header card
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
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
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
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${employee.roleDisplay} • ${employee.department}',
                                style: const TextStyle(
                                  color: AppTheme.mutedText,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                employee.id,
                                style: const TextStyle(
                                  color: AppTheme.teal,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Role Management Shortcuts
                  if (employee.isHrAdmin) ...[
                    const SectionTitle('Administration Hub'),
                    _buildMenuRow(
                      context,
                      icon: Icons.admin_panel_settings,
                      title: 'HR Administration Portal',
                      subtitle:
                          'Onboard staff, manage salaries, memos & surveys',
                      badge: 'Admin',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AdminDashboardScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (employee.isManager || employee.isHrAdmin) ...[
                    const SectionTitle('Team Leadership'),
                    _buildMenuRow(
                      context,
                      icon: Icons.assignment_turned_in,
                      title: 'Team Management & Approvals',
                      subtitle:
                          'Review direct reports leave requests & tickets',
                      badge: '${appState.pendingTeamLeavesCount} Pending',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ManagerApprovalsScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  const SectionTitle('Workspace Hub'),

                  // 4 Large Tappable Rows
                  _buildMenuRow(
                    context,
                    icon: Icons.poll,
                    title: 'Polls & Announcements',
                    subtitle: 'Vote in active surveys and view company updates',
                    badge:
                        '${appState.polls.where((p) => p.isLive).length} Live',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PollsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuRow(
                    context,
                    icon: Icons.location_on,
                    title: 'Outdoor Activity',
                    subtitle:
                        'Field visit check-ins and scheduled company events',
                    badge: appState.isOutdoorCheckedIn
                        ? 'Checked in'
                        : '${appState.outdoorActivities.where((a) => a.isFieldVisit).length} Visit',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OutdoorScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuRow(
                    context,
                    icon: Icons.support_agent,
                    title: 'Case Management',
                    subtitle:
                        'Raise and track IT, HR, and Admin support tickets',
                    badge: '${appState.openCasesCount} Open',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CasesScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuRow(
                    context,
                    icon: Icons.person,
                    title: 'My Profile',
                    subtitle:
                        'Personal information, emergency contacts & documents',
                    badge: null,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuRow(
                    context,
                    icon: Icons.settings,
                    title: 'Settings & Account',
                    subtitle:
                        'Cloud backend status, change password & sign out',
                    badge: null,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InfoCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.teal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppTheme.teal,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.navy.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: AppTheme.mutedText,
          ),
        ],
      ),
    );
  }
}
