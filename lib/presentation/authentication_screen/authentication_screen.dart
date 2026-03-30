import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/app_export.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen>
    with SingleTickerProviderStateMixin {
  bool _isLogin = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _medicalConditionsController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactPhoneController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedBloodType = 'A+';
  String _selectedRelationship = 'Spouse';

  final List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  final List<String> _relationships = [
    'Spouse',
    'Parent',
    'Sibling',
    'Child',
    'Friend',
    'Other',
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _medicalConditionsController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

Future<void> _handleLogin() async {
  if (!(_loginFormKey.currentState?.validate() ?? false)) return;

  setState(() => _isLoading = true);

  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context, rootNavigator: true).pushNamed('/home-page');
    }
  } on FirebaseAuthException catch (e) {
    setState(() => _isLoading = false);

    String message = "Login failed";

    if (e.code == 'user-not-found') {
      message = "No user found with this email";
    } else if (e.code == 'wrong-password') {
      message = "Incorrect password";
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

  Future<void> _handleRegister() async {
  if (!(_registerFormKey.currentState?.validate() ?? false)) return;

  setState(() => _isLoading = true);

  try {
    // 1️⃣ Create account in Firebase Authentication
    UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    final uid = userCredential.user!.uid;

    // 2️⃣ Save full user profile to Firestore
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      "fullname": _fullNameController.text.trim(),
      "email": _emailController.text.trim(),
      "phone": _phoneController.text.trim(),
      "address": '',
      "bloodType": _selectedBloodType,
      "medicalConditions": _medicalConditionsController.text.trim(),
      'emergencyContacts': [
        {
          'name': _emergencyContactNameController.text.trim(),
          'phone': _emergencyContactPhoneController.text.trim(),
          'relationship': _selectedRelationship,
        }
      ],
      'avatar': '', // optional default avatar url
    });

    setState(() => _isLoading = false);

    if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context, rootNavigator: true).pushNamed('/home-page');
    }
  } catch (e) {
    setState(() => _isLoading = false);
    debugPrint('Registration error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to register: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 2.h),
                _LogoSection(),
                SizedBox(height: 3.h),
                _isLogin
                    ? _LoginForm(
                        formKey: _loginFormKey,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        obscurePassword: _obscurePassword,
                        onTogglePassword: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        isLoading: _isLoading,
                        onLogin: _handleLogin,
                      )
                    : _RegisterForm(
                        formKey: _registerFormKey,
                        fullNameController: _fullNameController,
                        emailController: _emailController,
                        phoneController: _phoneController,
                        passwordController: _passwordController,
                        confirmPasswordController: _confirmPasswordController,
                        medicalConditionsController:
                            _medicalConditionsController,
                        emergencyContactNameController:
                            _emergencyContactNameController,
                        emergencyContactPhoneController:
                            _emergencyContactPhoneController,
                        obscurePassword: _obscurePassword,
                        obscureConfirmPassword: _obscureConfirmPassword,
                        onTogglePassword: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        onToggleConfirmPassword: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                        selectedBloodType: _selectedBloodType,
                        bloodTypes: _bloodTypes,
                        onBloodTypeChanged: (val) =>
                            setState(() => _selectedBloodType = val ?? 'A+'),
                        selectedRelationship: _selectedRelationship,
                        relationships: _relationships,
                        onRelationshipChanged: (val) => setState(
                          () => _selectedRelationship = val ?? 'Spouse',
                        ),
                        isLoading: _isLoading,
                        onRegister: _handleRegister,
                      ),
                SizedBox(height: 2.h),
                _ToggleAuthMode(
                  isLogin: _isLogin,
                  onToggle: () => setState(() {
                    _isLogin = !_isLogin;
                    _loginFormKey.currentState?.reset();
                    _registerFormKey.currentState?.reset();
                  }),
                ),
                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            color: AppTheme.primaryEmergency,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.emergencyCardShadow,
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: 'emergency',
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
        SizedBox(height: 1.5.h),
        Text(
          'Sagip Buhay',
          style: GoogleFonts.roboto(
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryEmergency,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          'Emergency Response & Disaster Coordination',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final bool isLoading;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.isLoading,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome Back', style: theme.textTheme.headlineSmall),
          SizedBox(height: 0.5.h),
          Text(
            'Sign in to access emergency services',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onTogglePassword,
              ),
            ),
            validator: (v) => (v == null || v.length < 6)
                ? 'Password must be at least 6 characters'
                : null,
          ),
          SizedBox(height: 2.5.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryEmergency,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 6.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Sign In',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController medicalConditionsController;
  final TextEditingController emergencyContactNameController;
  final TextEditingController emergencyContactPhoneController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final String selectedBloodType;
  final List<String> bloodTypes;
  final ValueChanged<String?> onBloodTypeChanged;
  final String selectedRelationship;
  final List<String> relationships;
  final ValueChanged<String?> onRelationshipChanged;
  final bool isLoading;
  final VoidCallback onRegister;

  const _RegisterForm({
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.medicalConditionsController,
    required this.emergencyContactNameController,
    required this.emergencyContactPhoneController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.selectedBloodType,
    required this.bloodTypes,
    required this.onBloodTypeChanged,
    required this.selectedRelationship,
    required this.relationships,
    required this.onRelationshipChanged,
    required this.isLoading,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Create Account', style: theme.textTheme.headlineSmall),
          SizedBox(height: 0.5.h),
          Text(
            'Register for Emergency Services',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          _SectionLabel(label: 'Personal Information'),
          SizedBox(height: 1.h),
          TextFormField(
            controller: fullNameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Full name is required'
                : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address *',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number *',
              prefixIcon: Icon(Icons.phone_outlined),
              hintText: '+63 9XX XXX XXXX',
            ),
            validator: (v) => (v == null || v.trim().length < 10)
                ? 'Enter a valid phone number'
                : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password *',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onTogglePassword,
              ),
            ),
            validator: (v) => (v == null || v.length < 6)
                ? 'Password must be at least 6 characters'
                : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: confirmPasswordController,
            obscureText: obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Confirm Password *',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onToggleConfirmPassword,
              ),
            ),
            validator: (v) =>
                v != passwordController.text ? 'Passwords do not match' : null,
          ),
          SizedBox(height: 2.h),
          _SectionLabel(label: 'Medical Information'),
          SizedBox(height: 1.h),
          DropdownButtonFormField<String>(
            initialValue: selectedBloodType,
            decoration: const InputDecoration(
              labelText: 'Blood Type *',
              prefixIcon: Icon(Icons.bloodtype_outlined),
            ),
            items: bloodTypes
                .map((bt) => DropdownMenuItem(value: bt, child: Text(bt)))
                .toList(),
            onChanged: onBloodTypeChanged,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: medicalConditionsController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Medical Conditions (optional)',
              prefixIcon: Icon(Icons.medical_information_outlined),
              hintText: 'e.g., Diabetes, Hypertension, Allergies...',
              alignLabelWithHint: true,
            ),
          ),
          SizedBox(height: 2.h),
          _SectionLabel(label: 'Emergency Contact'),
          SizedBox(height: 1.h),
          TextFormField(
            controller: emergencyContactNameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Contact Name *',
              prefixIcon: Icon(Icons.contact_emergency_outlined),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Emergency contact name is required'
                : null,
          ),
          SizedBox(height: 1.5.h),
          TextFormField(
            controller: emergencyContactPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Contact Phone *',
              prefixIcon: Icon(Icons.phone_in_talk_outlined),
              hintText: '+63 9XX XXX XXXX',
            ),
            validator: (v) => (v == null || v.trim().length < 10)
                ? 'Enter a valid phone number'
                : null,
          ),
          SizedBox(height: 1.5.h),
          DropdownButtonFormField<String>(
            initialValue: selectedRelationship,
            decoration: const InputDecoration(
              labelText: 'Relationship *',
              prefixIcon: Icon(Icons.people_outline),
            ),
            items: relationships
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: onRelationshipChanged,
          ),
          SizedBox(height: 3.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryEmergency,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 6.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Register for Emergency Services',
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppTheme.primaryEmergency,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppTheme.primaryEmergency,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ToggleAuthMode extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onToggle;

  const _ToggleAuthMode({required this.isLogin, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          isLogin ? "Don't have an account? " : 'Already have an account? ',
          style: theme.textTheme.bodyMedium,
        ),
        GestureDetector(
          onTap: onToggle,
          child: Text(
            isLogin ? 'Register' : 'Sign In',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.primaryEmergency,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
