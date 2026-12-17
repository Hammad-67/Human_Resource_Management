import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CasesScreen extends StatefulWidget {
  const CasesScreen({super.key});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  void _showRaiseCaseModal(BuildContext context) {
    String selectedCategory = 'IT';
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const Text(
                        'Raise a New Support Case',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Submit an internal issue to IT, HR, or Administration.',
                        style: TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category Dropdown
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.cardBorder),
                          color: AppTheme.pageBackground,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategory,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: AppTheme.navy,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'IT',
                                child:
                                    Text('IT — Hardware, Software & Network'),
                              ),
                              DropdownMenuItem(
                                value: 'HR',
                                child: Text('HR — Payroll, Leaves & Policies'),
                              ),
                              DropdownMenuItem(
                                value: 'Admin',
                                child:
                                    Text('Admin — Access, Facilities & Travel'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedCategory = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Title Field
                      const Text(
                        'Case Title (Required)',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          hintText: 'e.g. Monitor display flickering',
                          hintStyle: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                          ),
                          filled: true,
                          fillColor: AppTheme.pageBackground,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.cardBorder,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.cardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.teal,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Description Field
                      const Text(
                        'Description (Required)',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText:
                              'Describe what happened and where assistance is needed...',
                          hintStyle: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                          ),
                          filled: true,
                          fillColor: AppTheme.pageBackground,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.cardBorder,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.cardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.teal,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit Button
                      PrimaryButton(
                        label: 'Submit Case',
                        icon: Icons.send,
                        onPressed: () async {
                          final title = titleController.text.trim();
                          final description = descriptionController.text.trim();

                          if (title.isEmpty || description.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter both title and description.',
                                ),
                                backgroundColor: AppTheme.statusRedText,
                                duration: Duration(seconds: 2),
                              ),
                            );
                            return;
                          }

                          try {
                            await context.read<AppState>().addCase(
                                  category: selectedCategory,
                                  title: title,
                                  description: description,
                                );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Case not saved: ${e.toString().replaceAll('Exception: ', '')}'),
                                backgroundColor: AppTheme.errorRed,
                              ),
                            );
                            return;
                          }
                          if (!context.mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Case raised'),
                              backgroundColor: AppTheme.statusGreenText,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cases = appState.cases;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'Case Management',
            subtitle: 'Internal tickets and issue resolution',
            showBackButton: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Raise a new case button
                  PrimaryButton(
                    label: '+ Raise a new case',
                    icon: Icons.add,
                    onPressed: () => _showRaiseCaseModal(context),
                  ),
                  const SizedBox(height: 12),

                  // Tip box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.statusBlueBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.statusBlueText.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: AppTheme.statusBlueText,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tip: add photos and a short note — it speeds up resolution.',
                            style: TextStyle(
                              color: AppTheme.statusBlueText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Cases List
                  const SectionTitle('My Cases'),
                  if (cases.isEmpty)
                    const InfoCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No cases raised yet.',
                            style: TextStyle(color: AppTheme.mutedText),
                          ),
                        ),
                      ),
                    )
                  else
                    ...cases.map((c) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildCaseCard(context, c),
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

  Widget _buildCaseCard(BuildContext context, CaseItem c) {
    return InfoCard(
      onTap: () => _showCaseDetailModal(context, c),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.pageBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Text(
                  c.id,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusPill(c.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            c.title,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (c.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              c.description,
              style: const TextStyle(
                color: AppTheme.bodyText,
                fontSize: 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.update,
                size: 13,
                color: AppTheme.mutedText,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Updated ${c.updatedDate} • Assigned to ${c.assignedDesk}',
                  style: const TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCaseDetailModal(BuildContext context, CaseItem c) {
    final appState = context.read<AppState>();
    final canManage =
        appState.employee.isManager || appState.employee.isHrAdmin;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                      fontSize: 14,
                    ),
                  ),
                  StatusPill(c.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                c.title,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Category: ${c.category} • Desk: ${c.assignedDesk}',
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const Divider(height: 20),
              const Text(
                'Case Description',
                style: TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                c.description,
                style: const TextStyle(
                    color: AppTheme.bodyText, fontSize: 14, height: 1.4),
              ),
              if (canManage) ...[
                const Divider(height: 24),
                const Text(
                  'Update Status (Management)',
                  style: TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        context
                            .read<AppState>()
                            .updateCaseStatus(c.id, 'In Progress');
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('In Progress'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        context
                            .read<AppState>()
                            .updateCaseStatus(c.id, 'Resolved');
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Mark Resolved'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        context
                            .read<AppState>()
                            .updateCaseStatus(c.id, 'Closed');
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Close Case'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
