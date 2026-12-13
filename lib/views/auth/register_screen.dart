import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/constants/app_routes.dart';
import 'package:booknest_exam/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController authController = Get.find<AuthController>();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final confirmPasswordFocusNode = FocusNode();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    nameFocusNode.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();

    super.dispose();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name.';
    }

    if (value.trim().length > 120) {
      return 'Name cannot exceed 120 characters.';
    }

    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters.';
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }

    if (value != passwordController.text) {
      return 'Passwords do not match.';
    }

    return null;
  }

  Future<void> register() async {
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) return;

    final success = await authController.register(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted || !success) return;

    Get.offNamed(AppRoutes.login, arguments: emailController.text.trim());
  }

  Widget buildInputField({
    required String label,
    required String hint,
    required IconData prefixIcon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    required FocusNode focusNode,
    required TextInputAction textInputAction,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffixIcon,
    VoidCallback? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          autocorrect: false,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          cursorColor: const Color(0xFF5A6B8C),
          cursorHeight: 16,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400),
          decoration: InputDecoration(
            hoverColor: Colors.transparent,
            fillColor: Colors.white,
            filled: true,
            isDense: true,
            prefixIcon: Icon(
              prefixIcon,
              size: 20,
              color: const Color(0xFF292933),
            ),
            suffixIcon: suffixIcon,
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: const Color(0xFF85858D),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: const Color(0xFFDCE5F7).withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: const Color(0xFFDCE5F7).withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDCE5F7)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 30,
                      horizontal: 20,
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () => Get.back(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFEAE9EF),
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                size: 19,
                                color: Color(0xFF292933),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Create account",
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  height: 1.5,
                                ),
                              ),
                              Text(
                                "Join BookNest and save the books you love.",
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          buildInputField(
                            label: "Full name",
                            hint: "Enter your full name",
                            prefixIcon: Icons.person_outline,
                            controller: nameController,
                            focusNode: nameFocusNode,
                            validator: validateName,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onSubmitted: () => emailFocusNode.requestFocus(),
                          ),
                          const SizedBox(height: 14),
                          buildInputField(
                            label: "Email",
                            hint: "Enter your email",
                            prefixIcon: Icons.email_outlined,
                            controller: emailController,
                            focusNode: emailFocusNode,
                            validator: validateEmail,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onSubmitted: () => passwordFocusNode.requestFocus(),
                          ),
                          const SizedBox(height: 14),
                          Obx(
                            () => buildInputField(
                              label: "Password",
                              hint: "At least 6 characters",
                              prefixIcon: Icons.lock_outline,
                              controller: passwordController,
                              focusNode: passwordFocusNode,
                              validator: validatePassword,
                              obscureText: authController
                                  .isRegisterPasswordObscured
                                  .value,
                              textInputAction: TextInputAction.next,
                              onSubmitted: () =>
                                  confirmPasswordFocusNode.requestFocus(),
                              suffixIcon: IconButton(
                                onPressed:
                                    authController.toggleRegisterPassword,
                                icon: Icon(
                                  authController
                                          .isRegisterPasswordObscured
                                          .value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: const Color(0xFF85858D),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Obx(
                            () => buildInputField(
                              label: "Confirm password",
                              hint: "Re-enter your password",
                              prefixIcon: Icons.lock_outline,
                              controller: confirmPasswordController,
                              focusNode: confirmPasswordFocusNode,
                              validator: validateConfirmPassword,
                              obscureText: authController
                                  .isConfirmPasswordObscured
                                  .value,
                              textInputAction: TextInputAction.done,
                              onSubmitted: register,
                              suffixIcon: IconButton(
                                onPressed: authController.toggleConfirmPassword,
                                icon: Icon(
                                  authController.isConfirmPasswordObscured.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: const Color(0xFF85858D),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Obx(
                            () => SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: authController.isLoading.value
                                    ? null
                                    : register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandPrimary,
                                  disabledBackgroundColor: AppColors
                                      .brandPrimary
                                      .withValues(alpha: 0.7),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: authController.isLoading.value
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        "Sign Up",
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Already have an account? ",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Get.offNamed(AppRoutes.login),
                                child: Text(
                                  "Login",
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
