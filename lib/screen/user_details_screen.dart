import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../model/user_profile.dart';
import '../widgets/animated_press_scale.dart';
import '../widgets/feedback_step_indicator.dart';
import 'bug_description_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key, this.initialFullName, this.initialEmail});

  final String? initialFullName;
  final String? initialEmail;

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _fullNameController = TextEditingController(
    text: widget.initialFullName ?? '',
  );
  late final _emailController = TextEditingController(
    text: widget.initialEmail ?? '',
  );
  final _contactNumberController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _contactNumberController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) {
      final colors = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Please correct the highlighted fields.',
              style: TextStyle(color: colors.onError),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: colors.error,
          ),
        );
      return;
    }

    final profile = UserProfile(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      contactNumber: _contactNumberController.text.trim(),
      location: _locationController.text.trim(),
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BugDescriptionScreen(userProfile: profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const FeedbackStepAppBarTitle(
          title: 'Your details',
          currentStep: 1,
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: FeedbackStepIndicator(currentStep: 1),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            children: [
              const Text(
                'A little about you',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Add your contact details so we can keep your feedback connected to you.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              _inputField(
                controller: _fullNameController,
                label: 'Full name',
                hint: 'Enter your full name',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: _validateName,
              ),
              const SizedBox(height: 16),
              _inputField(
                controller: _emailController,
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),
              _inputField(
                controller: _contactNumberController,
                label: 'Contact number',
                hint: 'Enter your phone number',
                icon: Icons.call_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: _validateContactNumber,
              ),
              const SizedBox(height: 16),
              _inputField(
                controller: _locationController,
                label: 'Location',
                hint: 'City, country',
                icon: Icons.location_on_outlined,
                textCapitalization: TextCapitalization.words,
                validator: _validateLocation,
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 56,
                child: AnimatedPressScale(
                  child: FilledButton(
                    onPressed: _continue,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Continue to bug details'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  String? _validateName(String? value) {
    final requiredError = _required(value, 'Enter your full name');
    if (requiredError != null) return requiredError;

    final name = value!.trim();
    if (name.length < 2) return 'Enter a name with at least 2 characters';
    if (RegExp(r'\d').hasMatch(name)) return 'A name cannot contain numbers';
    return null;
  }

  String? _validateEmail(String? value) {
    final requiredError = _required(value, 'Enter your email address');
    if (requiredError != null) return requiredError;

    final email = value!.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validateContactNumber(String? value) {
    final requiredError = _required(value, 'Enter your contact number');
    if (requiredError != null) return requiredError;

    final phone = value!.trim();
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      return 'Enter a 10-digit phone number';
    }
    return null;
  }

  String? _validateLocation(String? value) {
    final requiredError = _required(value, 'Enter your location');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) return 'Enter a more specific location';
    return null;
  }
}
