import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SalaryScreen extends StatelessWidget {
  const SalaryScreen({super.key});

  void _showMonthPayslipModal(BuildContext context, SalaryMonth month) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payslip • ${month.monthYear}',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Credited ${month.creditedDate}',
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(month.status),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.pageBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Net Disbursed Pay',
                      style: TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PKR ${_formatNumber(month.netPay)}',
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildBreakdownRow(
                  'Basic Pay', 'PKR ${_formatNumber(month.basicPay)}'),
              const SizedBox(height: 8),
              _buildBreakdownRow(
                'Allowances',
                'PKR ${_formatNumber(month.allowances)}',
                color: AppTheme.statusGreenText,
              ),
              const SizedBox(height: 8),
              _buildBreakdownRow(
                'Deductions (Tax & EOBI)',
                '-PKR ${_formatNumber(month.deductions)}',
                color: AppTheme.statusRedText,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Column(
                  children: [
                    _buildSubRow(
                        'Income Tax', 'PKR ${_formatNumber(month.incomeTax)}'),
                    const SizedBox(height: 2),
                    _buildSubRow(
                        'EOBI Pension', 'PKR ${_formatNumber(month.eobi)}'),
                  ],
                ),
              ),
              const Divider(height: 24),
              _buildBreakdownRow(
                'Net Take-Home',
                'PKR ${_formatNumber(month.netPay)}',
                isBold: true,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Close Payslip',
                isSecondary: true,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _formatNumber(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }
    return buffer.toString().split('').reversed.join('');
  }

  static Widget _buildBreakdownRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isBold ? AppTheme.navy : AppTheme.bodyText,
              fontSize: isBold ? 15 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: color ?? (isBold ? AppTheme.navy : AppTheme.bodyText),
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  static Widget _buildSubRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '• $label',
          style: const TextStyle(
            color: AppTheme.mutedText,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.mutedText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currentSalary = appState.currentSalary;
    if (currentSalary == null) {
      return const Scaffold(
        backgroundColor: AppTheme.pageBackground,
        body: Column(children: [
          AppHeader(title: 'Salary', subtitle: 'Status and past 6 months'),
          Expanded(
              child: Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.account_balance_wallet_outlined,
                            size: 48, color: AppTheme.mutedText),
                        SizedBox(height: 12),
                        Text('No salary slips yet',
                            style: TextStyle(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        SizedBox(height: 4),
                        Text(
                            'Your payslips will appear here once HR publishes them.',
                            style: TextStyle(
                                color: AppTheme.mutedText, fontSize: 13),
                            textAlign: TextAlign.center),
                      ])))),
        ]),
      );
    }
    final months = appState.salaryMonths;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: Column(
        children: [
          const AppHeader(
            title: 'Salary',
            subtitle: 'Status and past 6 months',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Salary Highlight Card
                  const SectionTitle('Current Month'),
                  InfoCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              currentSalary.monthYear,
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            StatusPill(currentSalary.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'PKR ${_formatNumber(currentSalary.netPay)}',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Net pay • Credited ${currentSalary.creditedDate}',
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Payslip Breakdown Card
                  const SectionTitle('Payslip Breakdown'),
                  InfoCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _buildBreakdownRow(
                          'Basic Pay',
                          'PKR ${_formatNumber(currentSalary.basicPay)}',
                        ),
                        const SizedBox(height: 10),
                        _buildBreakdownRow(
                          'Allowances',
                          'PKR ${_formatNumber(currentSalary.allowances)}',
                          color: AppTheme.statusGreenText,
                        ),
                        const SizedBox(height: 10),
                        _buildBreakdownRow(
                          'Gross Salary',
                          'PKR ${_formatNumber(currentSalary.basicPay + currentSalary.allowances)}',
                        ),
                        const SizedBox(height: 10),
                        _buildBreakdownRow(
                          'Deductions',
                          '-PKR ${_formatNumber(currentSalary.deductions)}',
                          color: AppTheme.statusRedText,
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Column(
                            children: [
                              _buildSubRow(
                                'Income Tax',
                                'PKR ${_formatNumber(currentSalary.incomeTax)}',
                              ),
                              const SizedBox(height: 2),
                              _buildSubRow(
                                'EOBI Pension',
                                'PKR ${_formatNumber(currentSalary.eobi)}',
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 24),
                        _buildBreakdownRow(
                          'Net Pay',
                          'PKR ${_formatNumber(currentSalary.netPay)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  // Past 6 Months Card
                  const SectionTitle('Past 6 Months'),
                  InfoCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Net Salary Trend',
                          style: TextStyle(
                            color: AppTheme.navy,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Bar Chart built from plain Container widgets
                        SizedBox(
                          height: 140,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: months.reversed.map((month) {
                              // Scaled height: range 115k to 125k normalized to 25..65 px
                              const double minPay = 115000;
                              const double maxPay = 125000;
                              final clamped =
                                  month.netPay.clamp(minPay, maxPay);
                              final ratio =
                                  (clamped - minPay) / (maxPay - minPay);
                              final barHeight = 25.0 + (ratio * 40.0);

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      _showMonthPayslipModal(context, month),
                                  behavior: HitTestBehavior.opaque,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          '${(month.netPay / 1000).toStringAsFixed(1)}k',
                                          style: const TextStyle(
                                            color: AppTheme.mutedText,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: 22,
                                        height: barHeight,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.teal,
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(6),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        month.shortMonth,
                                        style: const TextStyle(
                                          color: AppTheme.navy,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        month.status,
                                        style: const TextStyle(
                                          color: AppTheme.statusGreenText,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Total (last ${months.length > 6 ? 6 : months.length} months):',
                                style: const TextStyle(
                                  color: AppTheme.navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              'PKR ${_formatNumber(appState.sixMonthsTotal)}',
                              style: const TextStyle(
                                color: AppTheme.teal,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap a month to view its payslip.',
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Download payslip',
                    icon: Icons.download,
                    isSecondary: true,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Payslip PDF download is not available yet. Ask HR for a copy.'),
                          duration: Duration(seconds: 2),
                          backgroundColor: AppTheme.navy,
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
}
