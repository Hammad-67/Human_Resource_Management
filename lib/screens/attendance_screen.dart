import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isCheckedIn = appState.isCheckedIn;
    final recent = appState.recentAttendance;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'Attendance',
            subtitle: 'Daily log and monthly summary',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Today's Status Card
                  const SectionTitle("Today's Attendance"),
                  InfoCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 270),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Today • ${AppState.formatWeekday(DateTime.now())}, ${AppState.formatDayLabel(DateTime.now())} ${DateTime.now().year}',
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            StatusPill(isCheckedIn
                                ? 'Present'
                                : (appState.todayCheckOutTime == '--'
                                    ? 'Not checked in'
                                    : 'Checked Out')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              isCheckedIn ? Icons.login : Icons.logout,
                              color: isCheckedIn
                                  ? AppTheme.statusGreenText
                                  : AppTheme.statusAmberText,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  isCheckedIn
                                      ? 'Logged: ${appState.todayCheckInTime}'
                                      : '${appState.todayCheckInTime} – ${appState.todayCheckOutTime}',
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appState.todayDuration == '--'
                              ? 'No shift logged yet today'
                              : 'Office • ${appState.todayDuration}',
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: isCheckedIn ? 'Check out' : 'Check in',
                          icon: isCheckedIn ? Icons.logout : Icons.login,
                          isSecondary:
                              isCheckedIn, // Navy when checked in, Teal when ready to check in
                          onPressed: () async {
                            final wasCheckedIn = isCheckedIn;
                            try {
                              await appState.toggleAttendanceCheckInOut();
                              if (!context.mounted) return;
                              final msg = wasCheckedIn
                                  ? 'Checked out at ${appState.todayCheckOutTime}'
                                  : 'Checked in at ${appState.todayCheckInTime}';
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(msg),
                                  backgroundColor: wasCheckedIn
                                      ? AppTheme.navy
                                      : AppTheme.statusGreenText,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Attendance not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                                  backgroundColor: AppTheme.errorRed,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  // October Summary Card
                  const SectionTitle('Attendance Summary'),
                  InfoCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem(
                          label: 'Present',
                          count: appState.presentCount,
                          color: AppTheme.statusGreenText,
                        ),
                        _buildDivider(),
                        _buildSummaryItem(
                          label: 'Late',
                          count: appState.lateCount,
                          color: AppTheme.statusAmberText,
                        ),
                        _buildDivider(),
                        _buildSummaryItem(
                          label: 'Absent',
                          count: appState.absentCount,
                          color: AppTheme.statusRedText,
                        ),
                        _buildDivider(),
                        _buildSummaryItem(
                          label: 'Leave',
                          count: appState.leaveCount,
                          color: AppTheme.statusBlueText,
                        ),
                      ],
                    ),
                  ),

                  // Recent Days List
                  const SectionTitle('Recent Days'),
                  if (recent.isEmpty)
                    const InfoCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No recent attendance logs.',
                            style: TextStyle(color: AppTheme.mutedText),
                          ),
                        ),
                      ),
                    )
                  else
                    ...recent.map((day) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildAttendanceDayCard(day),
                      );
                    }),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppTheme.cardBorder,
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.mutedText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceDayCard(AttendanceDay day) {
    final hasHours = day.checkIn != null && day.checkOut != null;

    return InfoCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.pageBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day.dayOfWeek.length > 3
                      ? day.dayOfWeek.substring(0, 3)
                      : day.dayOfWeek,
                  style: const TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  day.date.split(' ').first,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${day.dayOfWeek}, ${day.date}',
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(day.status),
                  ],
                ),
                const SizedBox(height: 4),
                if (hasHours)
                  Text(
                    '${day.checkIn} – ${day.checkOut}',
                    style: const TextStyle(
                      color: AppTheme.bodyText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  Text(
                    day.status == 'Leave'
                        ? 'Approved Full Day Leave'
                        : 'No punch record',
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 12,
                    ),
                  ),
                if (day.duration != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${day.location} • ${day.duration}',
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
