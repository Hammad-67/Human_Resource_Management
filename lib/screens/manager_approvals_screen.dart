import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ManagerApprovalsScreen extends StatefulWidget {
  const ManagerApprovalsScreen({super.key});

  @override
  State<ManagerApprovalsScreen> createState() => _ManagerApprovalsScreenState();
}

class _ManagerApprovalsScreenState extends State<ManagerApprovalsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showRejectDialog(BuildContext context, LeaveApplication leave) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          'Reject Leave Request (${leave.id})',
          style: const TextStyle(
              color: AppTheme.navy, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Applicant: ${leave.employeeName ?? "Team Member"} • ${leave.dates}',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              'Reason for Rejection',
              style: TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w600,
                  fontSize: 12),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'e.g., Critical release milestone on these dates',
                filled: true,
                fillColor: AppTheme.pageBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.cardBorder),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.mutedText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final reason = reasonController.text.trim();
              Navigator.of(ctx).pop();
              try {
                await context.read<AppState>().reviewLeave(
                      applicationId: leave.id,
                      employeeId: leave.employeeId ?? '',
                      leaveType: leave.type,
                      days: leave.days,
                      status: 'Rejected',
                      rejectionReason:
                          reason.isNotEmpty ? reason : 'Declined by manager',
                    );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      'Rejection not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                  backgroundColor: AppTheme.errorRed,
                ));
                return;
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Leave request rejected.')),
              );
            },
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final pendingLeaves = appState.teamLeaveApplications;

    final openCases =
        appState.cases.where((c) => c.status != 'Closed').toList();

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Team Management & Approvals'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.teal,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: AppTheme.lightNavyText,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Leave Requests'),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.teal,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${pendingLeaves.where((l) => l.status == "Pending").length}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Desk Tickets'),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.purple,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${openCases.length}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Leaves
          _buildLeaveApprovalsList(context, pendingLeaves),
          // Tab 2: Cases
          _buildCasesApprovalList(context, openCases),
        ],
      ),
    );
  }

  Widget _buildLeaveApprovalsList(
      BuildContext context, List<LeaveApplication> list) {
    if (list.isEmpty) {
      return const Center(
        child: Text('No leave applications found for your team.',
            style: TextStyle(color: AppTheme.mutedText)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final leave = list[index];
        final isPending = leave.status == 'Pending';

        return InfoCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppTheme.teal.withValues(alpha: 0.15),
                        child: Text(
                          leave.employeeName != null &&
                                  leave.employeeName!.isNotEmpty
                              ? leave.employeeName![0]
                              : 'E',
                          style: const TextStyle(
                              color: AppTheme.teal,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        leave.employeeName ?? 'Team Member',
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  StatusPill(leave.status),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.navy.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${leave.type} Leave (${leave.days} day${leave.days == 1 ? '' : 's'})',
                      style: const TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    leave.dates,
                    style: const TextStyle(
                        color: AppTheme.bodyText,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Reason: "${leave.reason}"',
                style: const TextStyle(
                    color: AppTheme.bodyText,
                    fontSize: 12,
                    fontStyle: FontStyle.italic),
              ),
              if (leave.rejectionReason != null &&
                  leave.rejectionReason!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Rejection Note: ${leave.rejectionReason}',
                  style:
                      const TextStyle(color: AppTheme.errorRed, fontSize: 11),
                ),
              ],
              if (isPending) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          side: const BorderSide(color: AppTheme.errorRed),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _showRejectDialog(context, leave),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          try {
                            await context.read<AppState>().reviewLeave(
                                  applicationId: leave.id,
                                  employeeId: leave.employeeId ?? '',
                                  leaveType: leave.type,
                                  days: leave.days,
                                  status: 'Approved',
                                );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  'Approval not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                              backgroundColor: AppTheme.errorRed,
                            ));
                            return;
                          }
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppTheme.successGreen,
                              content: Text(
                                  'Leave ${leave.id} approved successfully!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCasesApprovalList(BuildContext context, List<CaseItem> cases) {
    if (cases.isEmpty) {
      return const Center(
        child: Text('No active support tickets found.',
            style: TextStyle(color: AppTheme.mutedText)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: cases.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final c = cases[index];
        return InfoCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.id,
                    style: const TextStyle(
                      color: AppTheme.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  StatusPill(c.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                c.title,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'By ${c.employeeName ?? "Staff"} • ${c.category} • ${c.assignedDesk}',
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                c.description,
                style: const TextStyle(color: AppTheme.bodyText, fontSize: 13),
              ),
              const Divider(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      context
                          .read<AppState>()
                          .updateCaseStatus(c.id, 'In Progress');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Case ${c.id} set to In Progress')),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Mark In Progress',
                        style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<AppState>()
                          .updateCaseStatus(c.id, 'Resolved');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Case ${c.id} marked as Resolved!')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Mark Resolved',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
