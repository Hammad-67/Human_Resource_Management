import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SalaryUploadScreen extends StatefulWidget {
  const SalaryUploadScreen({super.key});

  @override
  State<SalaryUploadScreen> createState() => _SalaryUploadScreenState();
}

class _SalaryUploadScreenState extends State<SalaryUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _monthYearController = TextEditingController();
  final _shortMonthController = TextEditingController();
  final _basicController = TextEditingController();
  final _allowancesController = TextEditingController();
  final _taxController = TextEditingController();
  final _eobiController = TextEditingController();
  final _creditDateController = TextEditingController();
  String? _targetAuthId;

  @override
  void initState() {
    super.initState();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final now = DateTime.now();
    _monthYearController.text = '${months[now.month - 1]} ${now.year}';
    _shortMonthController.text = months[now.month - 1].substring(0, 3);
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    _creditDateController.text =
        '$lastDay ${_shortMonthController.text} ${now.year}';
  }

  String _status = 'Paid';
  bool _saving = false;

  @override
  void dispose() {
    _monthYearController.dispose();
    _shortMonthController.dispose();
    _basicController.dispose();
    _allowancesController.dispose();
    _taxController.dispose();
    _eobiController.dispose();
    _creditDateController.dispose();
    super.dispose();
  }

  int get _computedNetPay {
    final basic = int.tryParse(_basicController.text) ?? 0;
    final allow = int.tryParse(_allowancesController.text) ?? 0;
    final tax = int.tryParse(_taxController.text) ?? 0;
    final eobi = int.tryParse(_eobiController.text) ?? 0;
    return (basic + allow - tax - eobi).clamp(0, 99999999);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final basic = int.parse(_basicController.text);
      final allowances = int.parse(_allowancesController.text);
      final tax = int.parse(_taxController.text);
      final eobi = int.parse(_eobiController.text);
      final totalDeductions = tax + eobi;
      final net = basic + allowances - totalDeductions;

      final salary = SalaryMonth(
        monthYear: _monthYearController.text.trim(),
        shortMonth: _shortMonthController.text.trim(),
        netPay: net,
        basicPay: basic,
        allowances: allowances,
        deductions: totalDeductions,
        incomeTax: tax,
        eobi: eobi,
        status: _status,
        creditedDate: _creditDateController.text.trim(),
      );

      final employees = context.read<AppState>().allEmployees;
      final target =
          employees.where((e) => e.authId == _targetAuthId).firstOrNull ??
              (employees.isNotEmpty ? employees.first : null);
      if (target == null || target.authId.isEmpty) {
        throw Exception(
            'No employee selected. Refresh the staff directory first.');
      }
      if (net < 0) {
        throw Exception('Deductions cannot exceed basic pay + allowances.');
      }
      final targetEmpId = target.authId;
      await context.read<AppState>().addSalarySlip(
            targetEmployeeId: targetEmpId,
            salary: salary,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.successGreen,
            content: Text('Salary slip published to employee portal!'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.errorRed,
            content: Text('Error: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employees = context.watch<AppState>().allEmployees;
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Disburse Salary Slip'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Net pay preview card
              InfoCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Calculated Net Disbursal',
                      style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'PKR ${_computedNetPay.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                      style: const TextStyle(
                        color: AppTheme.teal,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (employees.isEmpty)
                      const Text(
                        'No employees loaded — refresh cloud data from Settings, then reopen this screen.',
                        style:
                            TextStyle(color: AppTheme.errorRed, fontSize: 12),
                        textAlign: TextAlign.center,
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: _targetAuthId ?? employees.first.authId,
                        decoration: const InputDecoration(
                          labelText: 'Employee',
                          filled: true,
                          fillColor: AppTheme.pageBackground,
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
                        ),
                        items: employees
                            .map((e) => DropdownMenuItem(
                                  value: e.authId,
                                  child: Text('${e.name} (${e.id})'),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => _targetAuthId = val),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              InfoCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Slip Breakdown',
                      style: TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildInput('Month & Year',
                              _monthYearController, 'e.g. Nov 2026'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInput(
                              'Abbr.', _shortMonthController, 'Nov'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildNumericInput('Basic Salary (PKR)', _basicController),
                    const SizedBox(height: 14),
                    _buildNumericInput(
                        'Allowances (PKR)', _allowancesController),
                    const SizedBox(height: 14),
                    _buildNumericInput(
                        'Income Tax Deduction (PKR)', _taxController),
                    const SizedBox(height: 14),
                    _buildNumericInput(
                        'EOBI Contribution (PKR)', _eobiController),
                    const SizedBox(height: 14),
                    _buildInput('Credit Date', _creditDateController,
                        'e.g. 30 Nov 2026'),
                    const SizedBox(height: 14),
                    const Text(
                      'Payment Status',
                      style: TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.pageBackground,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                        DropdownMenuItem(
                            value: 'Processing', child: Text('Processing')),
                        DropdownMenuItem(
                            value: 'Pending', child: Text('Pending')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _saving ? 'Uploading...' : 'Publish Salary Slip',
                      icon: _saving ? null : Icons.upload_file,
                      onPressed: _saving ? null : _handleSave,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumericInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          validator: (v) {
            final parsed = int.tryParse((v ?? '').trim());
            if (parsed == null) return 'Enter a whole number';
            if (parsed < 0) return 'Cannot be negative';
            return null;
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.pageBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildInput(
      String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppTheme.pageBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }
}
