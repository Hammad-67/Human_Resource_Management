import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'create_announcement_screen.dart';
import 'create_poll_screen.dart';

class PollsScreen extends StatelessWidget {
  const PollsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final polls = appState.polls;
    final announcements = appState.announcements;

    final livePolls = polls.where((p) => p.isLive).toList();
    final livePoll = livePolls.isNotEmpty ? livePolls.first : null;

    final closedPolls = polls.where((p) => !p.isLive).toList();

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      floatingActionButton: appState.employee.isHrAdmin
          ? FloatingActionButton.extended(
              backgroundColor: AppTheme.teal,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Post Memo / Poll'),
              onPressed: () => _showHrCreateActionSheet(context),
            )
          : null,
      body: Column(
        children: [
          const AppHeader(
            title: 'Polls & Notices',
            subtitle: 'Employee surveys and official announcements',
            showBackButton: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Poll Section
                  const SectionTitle('Live Poll'),
                  if (livePoll == null)
                    const InfoCard(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No live poll right now.',
                        style:
                            TextStyle(color: AppTheme.mutedText, fontSize: 13),
                      ),
                    )
                  else
                    _buildLivePollCard(context, livePoll, appState),

                  // Closed Polls Section
                  if (closedPolls.isNotEmpty) ...[
                    const SectionTitle('Closed Polls'),
                    ...closedPolls.map(
                      (poll) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildClosedPollCard(poll),
                      ),
                    ),
                  ],

                  // Official Announcements
                  const SectionTitle('Company Announcements'),
                  if (announcements.isEmpty)
                    const InfoCard(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No announcements yet.',
                        style:
                            TextStyle(color: AppTheme.mutedText, fontSize: 13),
                      ),
                    ),
                  ...announcements.map(
                    (announcement) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildAnnouncementCard(announcement),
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

  Widget _buildLivePollCard(
    BuildContext context,
    Poll poll,
    AppState appState,
  ) {
    final hasVoted = poll.userVotedOptionIndex != null;

    return InfoCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.statusGreenBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.fiber_manual_record,
                      color: AppTheme.statusGreenText,
                      size: 10,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: AppTheme.statusGreenText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Ends ${poll.endsDate}',
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            poll.question,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasVoted
                ? 'Thanks for voting! You selected: ${poll.userVotedOptionIndex! < poll.options.length ? poll.options[poll.userVotedOptionIndex!].text : ''}'
                : 'Select one option below to cast your vote:',
            style: TextStyle(
              color: hasVoted ? AppTheme.teal : AppTheme.mutedText,
              fontSize: 12,
              fontWeight: hasVoted ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 16),
          ...poll.options.asMap().entries.map((entry) {
            final idx = entry.key;
            final opt = entry.value;
            final isChosen = poll.userVotedOptionIndex == idx;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: hasVoted
                    ? null
                    : () async {
                        try {
                          await appState.votePoll(poll.id, idx);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Thanks for voting!'),
                              backgroundColor: AppTheme.teal,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Vote not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                              backgroundColor: AppTheme.errorRed,
                            ),
                          );
                        }
                      },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isChosen
                        ? AppTheme.teal.withValues(alpha: 0.08)
                        : AppTheme.pageBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isChosen ? AppTheme.teal : AppTheme.cardBorder,
                      width: isChosen ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  isChosen
                                      ? Icons.radio_button_checked
                                      : (hasVoted
                                          ? Icons.radio_button_unchecked
                                          : Icons.circle_outlined),
                                  size: 16,
                                  color: isChosen
                                      ? AppTheme.teal
                                      : AppTheme.mutedText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    opt.text,
                                    style: TextStyle(
                                      color: AppTheme.navy,
                                      fontSize: 14,
                                      fontWeight: isChosen
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${opt.percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: isChosen ? AppTheme.teal : AppTheme.navy,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Percentage progress bar using plain Container
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final fillWidth =
                                (opt.percentage / 100) * constraints.maxWidth;
                            return Container(
                              height: 8,
                              width: double.infinity,
                              color: AppTheme.cardBorder,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: fillWidth.clamp(0, constraints.maxWidth),
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isChosen
                                      ? AppTheme.teal
                                      : AppTheme.navy.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildClosedPollCard(Poll poll) {
    return InfoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  poll.question,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const StatusPill('Resolved'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Final result: ${poll.closedResultText ?? "Closed"} (${poll.endsDate})',
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          ...poll.options.map((opt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        opt.text,
                        style: const TextStyle(
                          color: AppTheme.bodyText,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${opt.percentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final fillWidth =
                            (opt.percentage / 100) * constraints.maxWidth;
                        return Container(
                          height: 6,
                          width: double.infinity,
                          color: AppTheme.pageBackground,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: fillWidth.clamp(0, constraints.maxWidth),
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppTheme.mutedText.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    return InfoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.campaign,
                      color: AppTheme.teal,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        announcement.title,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (announcement.isPinned) const StatusPill('Pinned'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            announcement.content,
            style: const TextStyle(
              color: AppTheme.bodyText,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            announcement.date,
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  void _showHrCreateActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'HR Admin Actions',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.teal.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.campaign, color: AppTheme.teal),
                ),
                title: const Text('Post Announcement',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Publish official company memo or notice'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const CreateAnnouncementScreen()),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.purple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.how_to_vote, color: AppTheme.purple),
                ),
                title: const Text('Create New Poll',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Launch interactive survey with choices'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreatePollScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
