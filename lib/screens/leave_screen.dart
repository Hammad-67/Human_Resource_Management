import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  String _selectedType = 'Annual';
  DateTime? _fromDate;
  DateTime? _toDate;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDateRange(DateTime from, DateTime to) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    if (from.year == to.year && from.month == to.month) {
      if (from.day == to.day) {
        return '${from.day} ${months[from.month - 1]} ${from.year}';
      }
      return '${from.day}–${to.day} ${months[from.month - 1]} ${from.year}';
    }
    return '${_formatDate(from)} – ${_formatDate(to)}';
  }

  Future<void> _pickFromDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? now,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.teal,
              onPrimary: Colors.white,
              onSurface: AppTheme.navy,
            ),
          ),
          child: child ?? const SizedBox(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(picked)) {
          _toDate = picked;
        }
      });
    }
  }

  Future<void> _pickToDate() async {
    final now = _fromDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? now,
      firstDate: _fromDate ?? DateTime(2025),
      lastDate: DateTime(2028),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.teal,
              onPrimary: Colors.white,
              onSurface: AppTheme.navy,
            ),
          ),
          child: child ?? const SizedBox(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _toDate = picked;
      });
    }
  }

  Future<void> _submitLeave() async {
    final reason = _reasonController.text.trim();

    if (_fromDate == null || _toDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both From and To dates.'),
          backgroundColor: AppTheme.statusRedText,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide a reason for the leave request.'),
          backgroundColor: AppTheme.statusRedText,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final dateRangeStr = _formatDateRange(_fromDate!, _toDate!);
    final days = _toDate!.difference(_fromDate!).inDays + 1;
    try {
      await context.read<AppState>().applyLeave(
            type: _selectedType,
            dates: dateRangeStr,
            reason: reason,
            days: days,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppTheme.statusRedText,
        ),
      );
      return;
    }
    if (!mounted) return;

    // Reset form
    setState(() {
      _selectedType = 'Annual';
      _fromDate = null;
      _toDate = null;
      _reasonController.clear();
    });

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leave request submitted'),
        backgroundColor: AppTheme.statusGreenText,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final balances = appState.leaveBalances;
    final applications = appState.leaveApplications;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'Leave Management',
            subtitle: 'Balances and applications',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balances Row
                  const SectionTitle('Leave Balances'),
                  if (balances.isEmpty)
                    const InfoCard(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No leave balances set up yet. Ask HR to add your quotas.',
                        style:
                            TextStyle(color: AppTheme.mutedText, fontSize: 13),
                      ),
                    )
                  else
                    Row(
                      children: balances.map((balance) {
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              right: balance == balances.last ? 0 : 8,
                            ),
                            child: _buildBalanceCard(balance),
                          ),
                        );
                      }).toList(),
                    ),

                  // Apply for Leave Form
                  const SectionTitle('Apply for Leave'),
                  InfoCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Leave Type',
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
                              value: _selectedType,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppTheme.navy,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Annual',
                                  child: Text('Annual Leave'),
                                ),
                                DropdownMenuItem(
                                  value: 'Sick',
                                  child: Text('Sick Leave'),
                                ),
                                DropdownMenuItem(
                                  value: 'Casual',
                                  child: Text('Casual Leave'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedType = val);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'From Date',
                                    style: TextStyle(
                                      color: AppTheme.navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: _pickFromDate,
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppTheme.cardBorder,
                                        ),
                                        color: AppTheme.pageBackground,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: AppTheme.teal,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _fromDate != null
                                                  ? _formatDate(_fromDate!)
                                                  : 'Select date',
                                              style: TextStyle(
                                                color: _fromDate != null
                                                    ? AppTheme.navy
                                                    : AppTheme.mutedText,
                                                fontSize: 13,
                                                fontWeight: _fromDate != null
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'To Date',
                                    style: TextStyle(
                                      color: AppTheme.navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: _pickToDate,
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppTheme.cardBorder,
                                        ),
                                        color: AppTheme.pageBackground,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: AppTheme.teal,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _toDate != null
                                                  ? _formatDate(_toDate!)
                                                  : 'Select date',
                                              style: TextStyle(
                                                color: _toDate != null
                                                    ? AppTheme.navy
                                                    : AppTheme.mutedText,
                                                fontSize: 13,
                                                fontWeight: _toDate != null
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Reason for Leave',
                          style: TextStyle(
                            color: AppTheme.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _reasonController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText:
                                'e.g. Family commitments, medical appointment',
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
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Submit request',
                          onPressed: _submitLeave,
                        ),
                      ],
                    ),
                  ),

                  // My Applications
                  const SectionTitle('My Applications'),
                  if (applications.isEmpty)
                    const InfoCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No leave applications submitted yet.',
                            style: TextStyle(color: AppTheme.mutedText),
                          ),
                        ),
                      ),
                    )
                  else
                    ...applications.map((app) {
                      return Padding(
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
                                  Icons.date_range,
                                  color: AppTheme.navy,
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
                                            '${app.type} Leave',
                                            style: const TextStyle(
                                              color: AppTheme.navy,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        StatusPill(app.status),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      app.dates,
                                      style: const TextStyle(
                                        color: AppTheme.teal,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      app.reason,
                                      style: const TextStyle(
                                        color: AppTheme.bodyText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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

  Widget _buildBalanceCard(LeaveBalance balance) {
    return InfoCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            balance.type,
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${balance.remaining} left',
              style: const TextStyle(
                color: AppTheme.navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'of ${balance.total} days',
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
