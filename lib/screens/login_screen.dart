import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController =
      TextEditingController(text: 'ahmed.raza@demo.worknest');
  final _passwordController = TextEditingController(text: 'Employee@123');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  void _enterDemoMode(AppState state) {
    ScaffoldMessenger.of(context).clearSnackBars();
    final email = _emailController.text.trim();
    if (email.contains('admin')) {
      state.loginAsDemoUser(
        demoEmployee: const Employee(
          id: 'EMP-1001',
          name: 'Zainab Malik',
          role: 'hr_admin',
          department: 'People & Culture',
          joinedDate: '10 Jan 2022',
          manager: 'Board of Directors',
          location: 'Lahore Head Office',
          shift: '09:00 AM - 06:00 PM',
          email: 'hr.admin@demo.worknest',
          phone: '+92 301 1111001',
          emergencyContact: 'Family Contact',
          documents: ['HR_Charter.pdf'],
        ),
      );
    } else if (email.contains('sara') || email.contains('manager')) {
      state.loginAsDemoUser(
        demoEmployee: const Employee(
          id: 'EMP-1020',
          name: 'Sara Khan',
          role: 'manager',
          department: 'Engineering',
          joinedDate: '15 Feb 2023',
          manager: 'Zainab Malik',
          location: 'Lahore Head Office',
          shift: '09:00 AM - 06:00 PM',
          email: 'sara.khan@demo.worknest',
          phone: '+92 301 2222020',
          emergencyContact: 'Family Contact',
          documents: ['Leadership_Contract.pdf'],
        ),
      );
    } else {
      state.loginAsDemoUser();
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final success = await state.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          backgroundColor: AppTheme.errorRed,
          content: Text(
            state.authError ??
                'Login failed. Please check credentials or run supabase_schema.sql.',
            style: const TextStyle(color: Colors.white),
          ),
          action: SnackBarAction(
            label: 'Demo Login',
            textColor: Colors.white,
            onPressed: () => _enterDemoMode(state),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                // Brand Header
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.navy,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.navy.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.hub_outlined,
                      color: AppTheme.teal,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'WorkNest',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enterprise Employee Hub & Workspace',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),

                // Login Form Card
                InfoCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Sign in to your workplace account',
                        style: TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Email Field
                      const Text(
                        'Work Email',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'name@worknest.app',
                          prefixIcon:
                              const Icon(Icons.email_outlined, size: 20),
                          filled: true,
                          fillColor: AppTheme.pageBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppTheme.cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppTheme.cardBorder),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your work email';
                          }
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password Field
                      const Text(
                        'Password',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: AppTheme.pageBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppTheme.cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppTheme.cardBorder),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      // Forgot password link
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: AppTheme.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Sign In Button
                      PrimaryButton(
                        label: appState.isLoading ? 'Signing In...' : 'Sign In',
                        icon: appState.isLoading ? null : Icons.login,
                        onPressed: appState.isLoading ? null : _handleLogin,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 46),
                          side: const BorderSide(color: AppTheme.teal),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.offline_bolt_outlined,
                            color: AppTheme.teal, size: 18),
                        label: const Text(
                          'Explore Demo Mode (Offline)',
                          style: TextStyle(
                              color: AppTheme.teal,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                        onPressed: () => _enterDemoMode(appState),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Demo Accounts Selector
                const SectionTitle('Demo Accounts (Quick Select)'),
                const Text(
                  'Tap any demo role below to auto-fill credentials for testing multi-role access:',
                  style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
                ),
                const SizedBox(height: 12),

                _buildDemoAccountTile(
                  roleName: 'HR Director (HR Admin)',
                  empId: 'EMP-1001',
                  email: 'hr.admin@demo.worknest',
                  password: 'Admin@123',
                  badgeColor: AppTheme.purple,
                  icon: Icons.shield_outlined,
                  description:
                      'Manage employees, salaries, announcements & polls',
                ),
                const SizedBox(height: 8),

                _buildDemoAccountTile(
                  roleName: 'Engineering Lead (Manager)',
                  empId: 'EMP-1020',
                  email: 'sara.khan@demo.worknest',
                  password: 'Manager@123',
                  badgeColor: AppTheme.blue,
                  icon: Icons.groups_outlined,
                  description:
                      'Approve team leave requests and resolve tickets',
                ),
                const SizedBox(height: 8),

                _buildDemoAccountTile(
                  roleName: 'Software Engineer (Employee)',
                  empId: 'EMP-1042',
                  email: 'ahmed.raza@demo.worknest',
                  password: 'Employee@123',
                  badgeColor: AppTheme.teal,
                  icon: Icons.badge_outlined,
                  description:
                      'Apply for leaves, track attendance, view salary slips',
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoAccountTile({
    required String roleName,
    required String empId,
    required String email,
    required String password,
    required Color badgeColor,
    required IconData icon,
    required String description,
  }) {
    final isSelected = _emailController.text == email;

    return InfoCard(
      padding: const EdgeInsets.all(12),
      onTap: () => _fillDemo(email, password),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: badgeColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        roleName,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        empId,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: isSelected ? AppTheme.teal : AppTheme.mutedText,
            size: 20,
          ),
        ],
      ),
    );
  }
}
