import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CreateEmployeeScreen extends StatefulWidget {
  const CreateEmployeeScreen({super.key});

  @override
  State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
}

class _CreateEmployeeScreenState extends State<CreateEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _designationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _managerController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'employee';
  String _selectedDept = 'Engineering';
  bool _submitting = false;

  final List<String> _departments = [
    'Engineering',
    'People & Culture',
    'Product Management',
    'UI/UX Design',
    'Finance & Accounts',
    'Operations',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    _phoneController.dispose();
    _managerController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      await context.read<AppState>().createEmployee(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            role: _selectedRole,
            department: _selectedDept,
            designation: _designationController.text.trim(),
            managerName: _managerController.text.trim(),
            phone: _phoneController.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.successGreen,
            content: Text(
                'Employee created. Share the initial password securely; they can reset it from the login screen.'),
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
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Onboard New Employee'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: InfoCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Employee Information',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Full Legal Name',
                  controller: _nameController,
                  hint: 'e.g. Usman Tariq',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'Work Email Address',
                  controller: _emailController,
                  hint: 'e.g. usman.tariq@worknest.app',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v == null || !v.contains('@')
                      ? 'Enter valid email'
                      : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'Initial Login Password',
                  controller: _passwordController,
                  hint: 'At least 8 characters',
                  icon: Icons.lock_outline,
                  obscureText: true,
                  validator: (v) => v == null || v.length < 8
                      ? 'Password must be at least 8 characters'
                      : null,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Access Role',
                  style: TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRole,
                  decoration: _inputDecoration(Icons.badge_outlined),
                  items: const [
                    DropdownMenuItem(
                        value: 'employee', child: Text('Regular Employee')),
                    DropdownMenuItem(
                        value: 'manager', child: Text('Team Manager / Lead')),
                    DropdownMenuItem(
                        value: 'hr_admin', child: Text('HR Administrator')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRole = val);
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'Department',
                  style: TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDept,
                  decoration: _inputDecoration(Icons.business_outlined),
                  items: _departments
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDept = val);
                  },
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'Job Designation / Title',
                  controller: _designationController,
                  hint: 'e.g. Senior Backend Engineer',
                  icon: Icons.work_outline,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'Direct Reporting Manager',
                  controller: _managerController,
                  hint: 'e.g. Sara Khan',
                  icon: Icons.supervisor_account_outlined,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'Contact Phone Number',
                  controller: _phoneController,
                  hint: 'e.g. +92 300 1234567',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _submitting ? 'Registering...' : 'Register Employee',
                  icon: _submitting ? null : Icons.check,
                  onPressed: _submitting ? null : _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: _inputDecoration(icon, hint: hint),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(IconData icon, {String? hint}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: AppTheme.pageBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.cardBorder),
      ),
    );
  }
}
