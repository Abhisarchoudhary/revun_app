import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:revun/app_pages/settings/accounts_detail/email_detail_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:revun/app_pages/settings/common_authentication_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/me_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class AccountDetailPage extends StatefulWidget {
  const AccountDetailPage({super.key});

  @override
  State<AccountDetailPage> createState() => _AccountDetailPageState();
}

class _AccountDetailPageState extends State<AccountDetailPage> {
  final Color _navyBlue = const Color(0xFF0B2545);

  @override
  void initState() {
    super.initState();
    context.read<AccountDetailCubit>().fetchAccountData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).accountDetailTitle),
      body: BlocBuilder<AccountDetailCubit, AccountDetailState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = state.userData;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20,
              ),
              child: Column(
                children: [
                  _buildAccountItem(
                    title: AppLocalizations.of(context).accountDetailName,
                    subtitle: _getDisplayName(userData),
                  ),
                  _buildAccountItem(
                    title: AppLocalizations.of(context).accountDetailPhoneNumber,
                    onTap: () {
                      NavigationService.navigateTo(AppRoutes.phoneDetailPage);
                    },
                    customSubtitle: Row(
                      children: [
                        const Text('🇨🇦', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          _getDisplayPhone(userData),
                          style: AppTextStyleSU.regular15(
                            AppColors.subTextColor2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildAccountItem(
                    title: AppLocalizations.of(context).email,
                    subtitle: _getDisplayEmail(userData),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EmailNotddedPage(),
                        ),
                      );
                    },
                  ),
                  _buildAccountItem(
                    title: AppLocalizations.of(context).password,
                    onTap: () {
                      final hasPassword =
                          context
                              .read<AuthCubit>()
                              .state
                              .userData
                              ?.hasPassword ??
                          false;
                      final navigator = Navigator.of(context);
                      if (hasPassword) {
                        navigator.push(
                          MaterialPageRoute(
                            builder:
                                (_) => AuthenticationScreen(
                                  title: AppLocalizations.of(
                                    context,
                                  ).accountDetailVerification,
                                  titleText: AppLocalizations.of(
                                    context,
                                  ).accountDetailCurrentPassword,
                                  onPasswordVerifiedWithPassword: (password) {
                                    navigator.pop();
                                    navigator.push(
                                      MaterialPageRoute(
                                        builder:
                                            (_) => ChangePasswordScreen(
                                              currentPassword: password,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                          ),
                        );
                      } else {
                        navigator.push(
                          MaterialPageRoute(
                            builder: (_) => const ChangePasswordScreen(),
                          ),
                        );
                      }
                    },
                    // customSubtitle: Row(
                    //   children: [
                    //     Icon(
                    //       Icons.lock,
                    //       size: 16,
                    //       color: AppColors.primaryColor,
                    //     ),
                    //     Text(
                    //       '********',
                    //       style: AppTextStyleSU.regular15(
                    //         AppColors.subTextColor2,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getDisplayName(MeData? userData) {
    if (userData == null) return '—';
    final first = userData.firstName ?? '';
    final last = userData.lastName ?? '';
    if (first.isEmpty && last.isEmpty) return '—';
    return '$first $last'.trim();
  }

  String _getDisplayPhone(MeData? userData) {
    if (userData == null) return '—';
    final countryCode = (userData.countryCode ?? '').replaceAll(
      RegExp(r'[^\d]'),
      '',
    );
    final phone = (userData.phoneNumber ?? '').replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) return '—';
    final last4 = phone.length >= 4 ? phone.substring(phone.length - 4) : phone;
    final prefix = countryCode.isNotEmpty ? '+$countryCode ' : '';
    return '$prefix(***) *** - $last4';
  }

  String _getDisplayEmail(MeData? userData) {
    if (userData == null) return '—';
    final email = userData.email ?? '';
    if (email.isEmpty) return '—';
    final atIndex = email.indexOf('@');
    if (atIndex <= 0) return email;
    final prefix = email.substring(0, atIndex);
    final domain = email.substring(atIndex);
    if (prefix.length <= 3) {
      return '$prefix**$domain';
    }
    return '${prefix.substring(0, 3)}**$domain';
  }

  Widget _buildAccountItem({
    required String title,
    String? subtitle,
    Widget? customSubtitle,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: InkWell(
        onTap: onTap,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                if (subtitle != null || customSubtitle != null) ...[
                  const SizedBox(height: 6),
                  customSubtitle ??
                      Text(
                        subtitle!,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ),
                      ),
                ],
              ],
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: _navyBlue),
          ],
        ),
      ),
    );
  }
}
