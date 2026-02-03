// import 'package:flutter/material.dart';
// import 'package:rypm_app/common_widget/common_appbar.dart';
// import 'package:rypm_app/theme/app_colors.dart';
// import 'package:rypm_app/utils/app_textstyle_su.dart';

// class ChangePasswordScreen extends StatefulWidget {
//   const ChangePasswordScreen({super.key});

//   @override
//   State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
// }

// class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
//   // Controllers
//   final TextEditingController _currentPassController = TextEditingController();
//   final TextEditingController _newPassController = TextEditingController();
//   final TextEditingController _confirmPassController = TextEditingController();

//   // Visibility State
//   bool _obscureCurrent = true;
//   bool _obscureNew = true;
//   bool _obscureConfirm = true;

//   // Validation State
//   bool _hasMinLength = false;
//   bool _hasSpecialChar = false;
//   bool _hasUpperCase = false;
//   bool _hasNumber = false;
//   bool _passwordsMatch = false;

//   // Form Validity Check
//   bool get _isFormValid =>
//       _currentPassController.text.isNotEmpty &&
//       _hasMinLength &&
//       _hasSpecialChar &&
//       _hasUpperCase &&
//       _hasNumber &&
//       _passwordsMatch;

//   @override
//   void initState() {
//     super.initState();
//     // Add listeners for real-time validation
//     _newPassController.addListener(_validateNewPassword);
//     _confirmPassController.addListener(_validatePasswordsMatch);
//   }

//   @override
//   void dispose() {
//     _currentPassController.dispose();
//     _newPassController.dispose();
//     _confirmPassController.dispose();
//     super.dispose();
//   }

//   void _validateNewPassword() {
//     final password = _newPassController.text;
//     setState(() {
//       _hasMinLength = password.length >= 8;
//       _hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
//       _hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
//       _hasNumber = RegExp(r'[0-9]').hasMatch(password);
//     });
//     // Re-check matching whenever the new password changes
//     _validatePasswordsMatch();
//   }

//   void _validatePasswordsMatch() {
//     setState(() {
//       _passwordsMatch =
//           _newPassController.text.isNotEmpty &&
//           _newPassController.text == _confirmPassController.text;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppbar(title: "change password"),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Create new password', style: AppTextStyles.header),
//             const SizedBox(height: 8),
//             const Text(
//               'Your new password must be different from previous used passwords.',
//               style: AppTextStyles.body,
//             ),
//             const SizedBox(height: 32),

//             // Current Password Field
//             _buildPasswordField(
//               controller: _currentPassController,
//               label: 'Current Password',
//               obscureText: _obscureCurrent,
//               onToggleVisibility:
//                   () => setState(() => _obscureCurrent = !_obscureCurrent),
//             ),
//             const SizedBox(height: 24),

//             // New Password Field
//             _buildPasswordField(
//               controller: _newPassController,
//               label: 'New Password',
//               obscureText: _obscureNew,
//               onToggleVisibility:
//                   () => setState(() => _obscureNew = !_obscureNew),
//             ),
//             const SizedBox(height: 8),

//             // Dynamic Validation Section
//             _buildValidationSection(),
//             const SizedBox(height: 24),

//             // Confirm Password Field
//             _buildPasswordField(
//               controller: _confirmPassController,
//               label: 'Confirm New Password',
//               obscureText: _obscureConfirm,
//               onToggleVisibility:
//                   () => setState(() => _obscureConfirm = !_obscureConfirm),
//             ),
//             const SizedBox(height: 40),

//             // Reset Button
//             SizedBox(
//               width: double.infinity,
//               height: 56,
//               child: ElevatedButton(
//                 onPressed:
//                     _isFormValid
//                         ? () {
//                           // TODO: Implement password reset logic
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text('Password Reset Successfully!'),
//                             ),
//                           );
//                         }
//                         : null, // Button is disabled if form is invalid
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primaryColorColor,
//                   disabledBackgroundColor: AppColors.disabledButton,
//                   foregroundColor: AppColors.textWhiteColor,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: const Text(
//                   'Reset password',
//                   style: AppTextStyles.button,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//           ],
//         ),
//       ),
//     );
//   }

//   // Reusable Password Text Field Widget
//   Widget _buildPasswordField({
//     required TextEditingController controller,
//     required String label,
//     required bool obscureText,
//     required VoidCallback onToggleVisibility,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: AppTextStyles.label),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           obscureText: obscureText,
//           style: AppTextStyles.input,
//           cursorColor: AppColors.primaryColor,
//           decoration: InputDecoration(
//             hintText: '••••••••',
//             hintStyle: AppTextStyles.input.copyWith(
//               color: AppColors.backButtonBorderColor,
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 18,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.backButtonBorderColor),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.backButtonBorderColor),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(
//                 color: AppColors.backButtonBorderColor,
               
//               ),
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 obscureText
//                     ? Icons.visibility_off_outlined
//                     : Icons.visibility_outlined,
//                 color: AppColors.subTextColor2,
//               ),
//               onPressed: onToggleVisibility,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Builds the validation UI based on the state of the new password field
//   Widget _buildValidationSection() {
//     // State 1: Field is empty (as seen in Password(1).png)
//     if (_newPassController.text.isEmpty) {
//       return Text(
//         'Must be at least 8 characters.',
//         style: AppTextStyleSU.regular14(AppColors.subTextColor2),
//       );
//     }

//     // State 2: User is typing, show checklist (as seen in Password(2).png)
//     return Column(
//       children: [
//         _buildValidationRow('Must be at least 8 characters.', _hasMinLength),
//         const SizedBox(height: 8),
//         _buildValidationRow(
//           'Must contain one special character.',
//           _hasSpecialChar,
//         ),
//         const SizedBox(height: 8),
//         _buildValidationRow(
//           'Must contain one uppercase letter.',
//           _hasUpperCase,
//         ),
//         const SizedBox(height: 8),
//         _buildValidationRow('Must contain one number.', _hasNumber),
//       ],
//     );
//   }

//   // Single validation row item (icon + text)
//   Widget _buildValidationRow(String text, bool isMet) {
//     final color = isMet ? AppColors.greenText : AppColors.subTextColor2;
//     // Use rounded check icons to match design
//     final icon =
//         isMet ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded;

//     return Row(
//       children: [
//         Icon(icon, color: color, size: 20),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Text(
//             text,
//             style: AppTextStyleSU.regular14(AppColors.subTextColor2),
//           ),
//         ),
//       ],
//     );
//   }
// }
