import 'package:flutter/material.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AccountEmailDetailsPage extends StatefulWidget {
  const AccountEmailDetailsPage({super.key});

  @override
  State<AccountEmailDetailsPage> createState() => _AccountEmailDetailsPageState();
}

class _AccountEmailDetailsPageState extends State<AccountEmailDetailsPage> {
  bool _isRecoveryEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).email,),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: Registered Number ---
            Text(
              AppLocalizations.of(context).accountEmailRegisteredNumber,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Flag Icon (Using Emoji for simplicity, or use Image.asset)
                const Text('🇨🇦', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  '+1 (***) *** - 2165',
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                const Spacer(),
                // Change Button
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppLocalizations.of(context).accountEmailChange,
                    style: AppTextStyleSU.bold16(AppColors.primaryColor),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --- SECTION 2: Recovery Number ---
            Text(
              AppLocalizations.of(context).accountEmailRecoveryNumber,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('🇨🇦', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  '+1 (***) *** - 6457',
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                const Spacer(),
                // Custom Toggle Switch
                SizedBox(
                  width: 50,
                  height: 30,
                  child: Switch(
                    value: _isRecoveryEnabled,
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.primaryColor,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: Colors.grey.shade300,
                    trackOutlineColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                    thumbIcon: MaterialStateProperty.resolveWith<Icon?>((
                      states,
                    ) {
                      if (states.contains(MaterialState.selected)) {
                        return const Icon(
                          Icons.check,
                          color: AppColors.primaryColor,
                          size: 16,
                        );
                      }
                      return const Icon(Icons.circle, color: Colors.transparent, size: 16);
                    }),
                    onChanged: (val) {
                      setState(() {
                        _isRecoveryEnabled = val;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            const Divider(color: AppColors.subTextColor2, thickness: 1),
            const SizedBox(height: 30),

            // --- SECTION 3: History ---
            Text(
              AppLocalizations.of(context).accountEmailHistory,
              style: AppTextStyleSU.bold16(AppColors.subTextColor2),
            ),
            const SizedBox(height: 20),

            _buildHistoryItem(
              phone: '+1 (***) *** - 2165',
              date: AppLocalizations.of(context).accountEmailNow,
            ),
            _buildHistoryItem(
              phone: '+1 (***) *** - 4567',
              date: '11:17 AM  12/11/2025',
            ),
            _buildHistoryItem(
              phone: '+1 (***) *** - 2165',
              date: '02:18 PM  21/02/2025',
              label: AppLocalizations.of(context).accountEmailSignedUpWith,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem({
    required String phone,
    required String date,
    String label = 'Updated to',
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
              children: [
                TextSpan(text: '$label '),
                TextSpan(text: phone), // Phone number stays regular/same color
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(date, style: AppTextStyleSU.regular14(AppColors.subTextColor2)),
        ],
      ),
    );
  }
}
