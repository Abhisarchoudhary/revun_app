import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/autopay_setup_cancel_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/change_password_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/document_vault_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/emergency_in_home_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_harassment_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_maintenance_issue_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/identity_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/list_property_homeswipe_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/maintainence_request_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/pay_rent_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/renew_lease.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/rent_recipt.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/stay_safe_meeting_roommate_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/sublet_unit_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/tenant_stops_paying_rent_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/view_financial_statement_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/wallet_add_withdraw_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class HelpSectionHomePage extends StatefulWidget {
  const HelpSectionHomePage({super.key});

  @override
  State<HelpSectionHomePage> createState() => _HelpSectionHomePageState();
}

class _HelpSectionHomePageState extends State<HelpSectionHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  late final List<String> _commonTopics;
  late List<String> _filteredTopics;
  bool _showSuggestions = false;
  bool _topicsExpanded = false;

  // Map common topics to a logical category.
  final Map<String, String> _topicCategory = {
    'How do I change my password or email?': 'Getting Started & Account',
    'How do I verify my identity?': 'Getting Started & Account',

    // Stay & Maintenance
    'My maintenance request hasn\'t been answered yet.': 'Stay & Maintenance',
    'How do I pay my rent online?': 'Stay & Maintenance',
    'How do I report a maintenance issue in my home?': 'Stay & Maintenance',
    // Document Vault & Privacy
    'What documents are required for the Document Vault?':
        'Document Vault & Privacy',
    // Safety & Security
    'What should I do in case of an emergency in my home?': 'Safety & Security',
    'How do I report harassment or inappropriate behavior?':
        'Safety & Security',
    'How can I stay safe when meeting a potential roommate?':
        'Safety & Security',
    // Wallet & Payments
    'How do I add or withdraw money from my Wallet?': 'Wallet & Payments',
    'How do I set up or cancel AutoPay for my rent?': 'Wallet & Payments',
    // Property Management
    'Where can I find my rent receipts for tax season?': 'Stay & Maintenance',
    'How do I renew my lease or give notice to leave?': 'Stay & Maintenance',
    'Can I sublet my unit?': 'Property Management',
    'How do I view my property\'s financial statement?': 'Property Management',
    'What happens if my tenant stops paying rent?': 'Property Management',
    'How do I list a new property on HomeSwipe?': 'Property Management',
    // 'How do I list a new property on Revun?': 'Property Management',
  };

  @override
  void initState() {
    super.initState();
    _commonTopics = [
      'How do I change my password or email?',
      'How do I verify my identity?',
      'How do I pay my rent online?',
      'My maintenance request hasn\'t been answered yet.',
      'Where can I find my rent receipts for tax season?',
      'How do I renew my lease or give notice to leave?',
      'Can I sublet my unit?',
      'How do I view my property\'s financial statement?',
      'What happens if my tenant stops paying rent?',
      'How do I list a new property on HomeSwipe?',
      'How do I report a maintenance issue in my home?',
      'What documents are required for the Document Vault?',
      'What should I do in case of an emergency in my home?',
      'How do I report harassment or inappropriate behavior?',
      'How can I stay safe when meeting a potential roommate?',
      'How do I add or withdraw money from my Wallet?',
      'How do I set up or cancel AutoPay for my rent?',
      // 'How do I list a new property on Revun?',
    ];
    _filteredTopics = List<String>.from(_commonTopics);
    _searchFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _searchFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).helpSectionFaqsTitle),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Rich Text Title
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).helpSectionHowCanPrefix,
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).helpSectionWeHelp,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).helpSectionYouTodaySuffix,
                  ),
                ],
              ),
            ),
            30.verticalSpace,

            // 2. Search Bar + Dropdown Suggestions
            TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).search,
                hintStyle: AppTextStyleSU.semiBold16(
                  AppColors.buttonDisabledColor,
                ).copyWith(fontWeight: FontWeight.w400),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.buttonDisabledColor,
                  size: 22,
                ),
                suffixIcon:
                    _searchController.text.isNotEmpty
                        ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.buttonDisabledColor,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _filteredTopics = List<String>.from(
                                _commonTopics,
                              );
                              _showSuggestions = false;
                            });
                          },
                        )
                        : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primaryColor),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                final query = value.trim().toLowerCase();
                setState(() {
                  if (query.isEmpty) {
                    _filteredTopics = List<String>.from(_commonTopics);
                    _showSuggestions = false;
                  } else {
                    _filteredTopics =
                        _commonTopics
                            .where(
                              (topic) => topic.toLowerCase().contains(query),
                            )
                            .toList();
                    _showSuggestions = _filteredTopics.isNotEmpty;
                  }
                });
              },
              onSubmitted: (value) {
                final query = value.trim().toLowerCase();
                if (query.isEmpty) return;
                final match = _commonTopics.firstWhere(
                  (topic) => topic.toLowerCase().contains(query),
                  orElse: () => '',
                );
                if (match.isNotEmpty) {
                  setState(() {
                    _showSuggestions = false;
                  });
                  _navigateToTopic(match);
                }
              },
            ),
            if (_showSuggestions) _buildSearchSuggestions(),
            20.verticalSpace,
            // 3. Common Topics Section (top 10 by default; expand to show all)
            Text(
              AppLocalizations.of(context).helpSectionCommonTopics,
              style: AppTextStyleSU.bold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            14.verticalSpace,
            ...(_topicsExpanded
                    ? _filteredTopics
                    : _filteredTopics.take(10).toList())
                .map(_buildLinkText),

            const SizedBox(height: 20),
            if (_filteredTopics.length > 10)
              Center(
                child: InkWell(
                  onTap: () {
                    setState(() => _topicsExpanded = !_topicsExpanded);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      _topicsExpanded
                          ? AppLocalizations.of(context).helpSectionShowLess
                          : AppLocalizations.of(context).helpSectionViewAllTopics,
                      style: AppTextStyleSU.bold14(
                        AppColors.subTextColor2,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 40),

            // 4. Categories Section
            Text(
              AppLocalizations.of(context).helpSectionCategories,
              style: AppTextStyleSU.bold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 10.h),

            _buildCategoryItem(
              'Getting Started & Account',
              AppLocalizations.of(context).helpSectionGettingStartedSubtitle,
            ),
            // _buildCategoryItem(
            //   'Rent & Payments',
            //   'Paying rent, Receiving payouts, Tax documents',
            // ),
            _buildCategoryItem(
              'Stay & Maintenance',
              AppLocalizations.of(context).helpSectionStayMaintenanceSubtitle,
            ),
            // _buildCategoryItem(
            //   'Leasing & Applications',
            //   'Applying, Screening tenants, Signing leases',
            // ),
            _buildCategoryItem(
              'Document Vault & Privacy',
              AppLocalizations.of(context).helpSectionDocumentVaultSubtitle,
            ),
            _buildCategoryItem(
              'Safety & Security',
              AppLocalizations.of(context).helpSectionSafetySecuritySubtitle,
            ),
            _buildCategoryItem(
              'Wallet & Payments',
              AppLocalizations.of(context).helpSectionWalletPaymentsSubtitle,
            ),
            _buildCategoryItem(
              'Property Management',
              AppLocalizations.of(context).helpSectionPropertyManagementSubtitle,
            ),

            // _buildCategoryItem(
            //   'Vendor & Services',
            //   'Hiring cleaners, Plumbers, Third-party tools',
            // ),
            // _buildCategoryItem(
            //   'Technical Support',
            //   'App bugs, Crashes, Data export',
            // ),
            // const SizedBox(height: 20),
            // Center(
            //   child: Text(
            //     'Load all categories',
            //     style: AppTextStyleSU.regular14(
            //       AppColors.subTextColor2,
            //     ).copyWith(fontWeight: FontWeight.w700),
            //   ),
            // ),
            const SizedBox(height: 40),
          ],
        ),
      ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_searchFocusNode]),
            ),
        ],
      ),
    );
  }

  // Helper for the Blue Link Questions
  Widget _buildLinkText(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15.h),
      child: InkWell(
        onTap: () {
          _navigateToTopic(text);
        },
        child: Text(
          text,
          style: AppTextStyleSU.regular16(
            AppColors.blueSegment,
            textHeight: 1.4,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// Dropdown-style suggestion list under the search field.
  Widget _buildSearchSuggestions() {
    if (_filteredTopics.isEmpty) return const SizedBox.shrink();

    final suggestions = _filteredTopics.take(6).toList();

    return Container(
      // margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        border: Border.all(color: AppColors.buttonDisabledColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...suggestions.map(
            (text) => InkWell(
              onTap: () {
                setState(() {
                  _searchController.text = text;
                  _showSuggestions = false;
                });
                _navigateToTopic(text);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text,
                    style: AppTextStyleSU.regular16(
                      AppColors.blueSegment,
                      textHeight: 1.4,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
          if (_filteredTopics.length > suggestions.length) ...[
            Divider(height: 1, color: AppColors.backButtonBorderColor),
            InkWell(
              onTap: () {
                setState(() {
                  _showSuggestions = false;
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context).helpSectionViewAllResults,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Helper for the Category List Items
  Widget _buildCategoryItem(String title, String subtitle) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: InkWell(
        onTap: () {
          final topics =
              _topicCategory.entries
                  .where((entry) => entry.value == title)
                  .map((entry) => entry.key)
                  .toList();
          NavigationService.navigateTo(
            AppRoutes.helpCenterCategoryPage,
            arguments: {'title': title, 'topics': topics},
          );
        },
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    subtitle,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToTopic(String text) {
    switch (text) {
      case 'How do I change my password or email?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChangePasswordPage()),
        );
        // NavigationService.navigateTo(AppRoutes.helpCenterChangePasswordPage);
        break;
      case 'How do I verify my identity?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => IdentityPage()),
        );
        // NavigationService.navigateTo(AppRoutes.helpCenterIdentityPage);
        break;
      case 'How do I pay my rent online?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PayRentPage()),
        );
        break;
      case 'My maintenance request hasn\'t been answered yet.':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MaintenanceRequestPendingPage(),
          ),
        );
        break;
      case 'How do I report a maintenance issue in my home?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HowToReportMaintenanceIssuePage(),
          ),
        );
        break;
      case 'How do I renew my lease or give notice to leave?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RenewLeasePage()),
        );
        break;
      case 'Where can I find my rent receipts for tax season?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RentReceiptTaxSeasonPage(),
          ),
        );
        break;
      case 'What should I do in case of an emergency in my home?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EmergencyInHomePage()),
        );
        break;
      case 'How do I report harassment or inappropriate behavior?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HowToReportHarassmentPage(),
          ),
        );
        break;
      case 'How can I stay safe when meeting a potential roommate?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const StaySafeMeetingRoommatePage(),
          ),
        );
        break;
      case 'What happens if my tenant stops paying rent?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TenantStopsPayingRentPage(),
          ),
        );
        break;
      case 'How do I view my property\'s financial statement?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ViewFinancialStatementPage(),
          ),
        );
        break;
      // case 'How do I list a new property on Revun?':
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => const ListPropertyRevunPage(),
      //     ),
      //   );
      //   break;
      case 'How do I list a new property on HomeSwipe?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ListPropertyHomeSwipePage(),
          ),
        );
        break;
      case 'Can I sublet my unit?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SubletUnitPage()),
        );
        break;
      case 'How do I add or withdraw money from my Wallet?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WalletAddWithdrawPage(),
          ),
        );
        break;
      case 'How do I set up or cancel AutoPay for my rent?':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AutoPaySetupCancelPage(),
          ),
        );
        break;
      case 'What documents are required for the Document Vault?':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DocumentVaultPage()),
        );
        break;
      default:
        // Fallback: existing generic detail page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChangePasswordPage()),
        );
    }
  }
}
