import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'admin_dashboard_screen.dart';
import 'cases_screen.dart';
import 'manager_approvals_screen.dart';
import 'notifications_screen.dart';
import 'polls_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final employee = appState.employee;
    final latestLeave = appState.leaveApplications.isNotEmpty
        ? appState.leaveApplications.first
        : null;
    final salary = appState.currentSalary;
    final annualBalance =
        appState.leaveBalances.where((b) => b.type == 'Annual').firstOrNull;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          AppHeader(
            title: '$greeting, ${employee.firstName}',
            subtitle: '${employee.roleDisplay} • ${employee.id}',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.notifications_none,
                          color: Colors.white, size: 24),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const NotificationsScreen()),
                        );
                      },
                    ),
                    if (appState.unreadNotificationsCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppTheme.errorRed,
                            shape: BoxShape.circle,
                          ),
                          constraints:
                              const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            '${appState.unreadNotificationsCount}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.teal,
                  child: Text(
                    employee.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Role Workspace Shortcuts
                  if (employee.isHrAdmin) ...[
                    InfoCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.purple.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                                Icons.admin_panel_settings_outlined,
                                color: AppTheme.purple,
                                size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'HR Admin Portal',
                                  style: TextStyle(
                                      color: AppTheme.navy,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Manage staff, salaries & company memos',
                                  style: TextStyle(
                                      color: AppTheme.mutedText, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.purple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const AdminDashboardScreen()),
                              );
                            },
                            child: const Text('Admin Hub',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else if (employee.isManager) ...[
                    InfoCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.blue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.groups_outlined,
                                color: AppTheme.blue, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Team Approvals',
                                  style: TextStyle(
                                      color: AppTheme.navy,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${appState.pendingTeamLeavesCount} pending requests',
                                  style: const TextStyle(
                                      color: AppTheme.mutedText, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const ManagerApprovalsScreen()),
                              );
                            },
                            child: const Text('Review',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Today Card
                  const SectionTitle("Today's Status"),
                  InfoCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 270),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 15,
                                    color: AppTheme.mutedText,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Today • ${AppState.formatWeekday(DateTime.now())}, ${AppState.formatDayLabel(DateTime.now())} ${DateTime.now().year}',
                                        style: const TextStyle(
                                          color: AppTheme.bodyText,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StatusPill(
                                  appState.isCheckedIn
                                      ? 'Present'
                                      : 'Checked Out',
                                ),
                                const SizedBox(width: 6),
                                const StatusPill('Office'),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          appState.isCheckedIn
                              ? 'Checked in ${appState.todayCheckInTime}'
                              : (appState.todayCheckOutTime == '--'
                                  ? 'Not checked in yet'
                                  : 'Checked out ${appState.todayCheckOutTime}'),
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appState.isCheckedIn
                              ? 'Working on site • ${employee.shift}'
                              : (appState.todayDuration == '--'
                                  ? 'Tap Attendance to check in'
                                  : 'Total shift: ${appState.todayDuration} logged'),
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quick Actions Grid
                  const SectionTitle('Quick Actions'),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.account_balance_wallet,
                          title: 'Salary',
                          value: salary == null
                              ? 'No slips yet'
                              : 'PKR ${salary.netPay.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                          subtitle: salary == null
                              ? 'Awaiting HR'
                              : '${salary.shortMonth} • ${salary.status}',
                          onTap: () => appState.setTabIndex(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.calendar_month,
                          title: 'Leave',
                          value: annualBalance == null
                              ? 'No balance'
                              : '${annualBalance.remaining} days left',
                          subtitle: 'Annual balance',
                          onTap: () => appState.setTabIndex(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.access_time,
                          title: 'Attendance',
                          value:
                              '${appState.presentCount} present, ${appState.lateCount} late',
                          subtitle: 'Attendance summary',
                          onTap: () => appState.setTabIndex(3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.support_agent,
                          title: 'Cases',
                          value: '${appState.openCasesCount} open',
                          subtitle: 'Helpdesk tickets',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CasesScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // This Week Section
                  const SectionTitle('This Week'),
                  InfoCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.teal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.payment,
                                color: AppTheme.teal,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    salary == null
                                        ? 'Salary: no slips yet'
                                        : 'Salary for ${salary.monthYear}: ${salary.status}',
                                    style: const TextStyle(
                                      color: AppTheme.navy,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    salary == null
                                        ? 'HR has not published a payslip yet'
                                        : 'Net pay PKR ${salary.netPay} • Credited ${salary.creditedDate}',
                                    style: const TextStyle(
                                      color: AppTheme.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const StatusPill('Paid'),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.navy.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.event_note,
                                color: AppTheme.navy,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    latestLeave != null
                                        ? '${latestLeave.type} leave request'
                                        : 'Leave request',
                                    style: const TextStyle(
                                      color: AppTheme.navy,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    latestLeave != null
                                        ? '${latestLeave.dates} • ${latestLeave.status}'
                                        : 'No leave requests yet',
                                    style: const TextStyle(
                                      color: AppTheme.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (latestLeave != null)
                              StatusPill(latestLeave.status),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Announcements Section
                  SectionTitle(
                    'Announcements',
                    trailing: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(50, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PollsScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'View all',
                        style: TextStyle(
                          color: AppTheme.teal,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  if (appState.announcements.isEmpty)
                    const InfoCard(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'No announcements yet.',
                        style:
                            TextStyle(color: AppTheme.mutedText, fontSize: 13),
                      ),
                    )
                  else
                    ...appState.announcements.take(2).map(
                          (announcement) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InfoCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          announcement.title,
                                          style: const TextStyle(
                                            color: AppTheme.navy,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (announcement.isPinned)
                                        const StatusPill('Pinned'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    announcement.content,
                                    style: const TextStyle(
                                      color: AppTheme.bodyText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppTheme.teal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
