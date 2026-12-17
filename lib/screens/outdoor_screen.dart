import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class OutdoorScreen extends StatelessWidget {
  const OutdoorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isCheckedIn = appState.isOutdoorCheckedIn;
    final activities = appState.outdoorActivities;

    final fieldVisits = activities.where((a) => a.isFieldVisit).toList();
    final fieldVisit = fieldVisits.isNotEmpty ? fieldVisits.first : null;

    final upcoming = activities
        .where((a) => !a.isFieldVisit && a.status.toLowerCase() == 'upcoming')
        .toList();

    final past = activities
        .where((a) => !a.isFieldVisit && a.status.toLowerCase() == 'completed')
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'Outdoor Activity',
            subtitle: 'Field visit check-ins and scheduled events',
            showBackButton: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Today's Field Visit Section
                  const SectionTitle("Today's Field Visit"),
                  InfoCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: AppTheme.teal,
                                    size: 18,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Client Site Audit',
                                      style: TextStyle(
                                        color: AppTheme.navy,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(isCheckedIn ? 'Checked in' : 'Office'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          fieldVisit?.title ?? 'No field visit scheduled',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: AppTheme.mutedText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              fieldVisit?.time ??
                                  'Scheduled visits will appear here',
                              style: const TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (!isCheckedIn && fieldVisit != null)
                          PrimaryButton(
                            label: 'Check in at location',
                            icon: Icons.my_location,
                            isSecondary: true,
                            onPressed: () async {
                              try {
                                await appState.checkInOutdoorLocation();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Checked in at ${fieldVisit.location}'),
                                    backgroundColor: AppTheme.statusGreenText,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Check-in not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                                    backgroundColor: AppTheme.errorRed,
                                  ),
                                );
                              }
                            },
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.statusGreenBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.statusGreenText
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: AppTheme.statusGreenText,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      fieldVisit?.status ?? 'Checked in',
                                      style: const TextStyle(
                                        color: AppTheme.statusGreenText,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Upcoming Activities Section
                  const SectionTitle('Upcoming Activities'),
                  if (upcoming.isEmpty)
                    const InfoCard(
                        padding: EdgeInsets.all(14),
                        child: Text('No upcoming activities.',
                            style: TextStyle(
                                color: AppTheme.mutedText, fontSize: 13))),
                  ...upcoming.map(
                    (act) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.teal.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                act.title.contains('Cricket')
                                    ? Icons.sports_cricket
                                    : Icons.terrain,
                                color: AppTheme.teal,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          act.title,
                                          style: const TextStyle(
                                            color: AppTheme.navy,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const StatusPill('Upcoming'),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    act.time,
                                    style: const TextStyle(
                                      color: AppTheme.teal,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    act.attendeesCount != null
                                        ? '${act.location} • ${act.attendeesCount} going'
                                        : act.location,
                                    style: const TextStyle(
                                      color: AppTheme.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Past Activities Section
                  const SectionTitle('Past Activities'),
                  if (past.isEmpty)
                    const InfoCard(
                        padding: EdgeInsets.all(14),
                        child: Text('No past activities.',
                            style: TextStyle(
                                color: AppTheme.mutedText, fontSize: 13))),
                  ...past.map(
                    (act) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.pageBackground,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.task_alt,
                                color: AppTheme.statusGreenText,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          act.title,
                                          style: const TextStyle(
                                            color: AppTheme.navy,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const StatusPill('Completed'),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${act.location} • Completed on ${act.time}',
                                    style: const TextStyle(
                                      color: AppTheme.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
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
