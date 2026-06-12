import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/loan/loan_dashboard_screen.dart';
import 'package:revun/app_pages/my_investments/transactions/my_investments_tab.dart';
import 'package:revun/app_pages/my_stays/payment/payment_models.dart';
import 'package:revun/app_pages/my_stays/payment/payment_screen.dart';
import 'package:revun/app_pages/my_stays/payment/payment_success_screen.dart';
import 'package:revun/app_pages/my_stays/transaction.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/app_pages/wallet/add_funds/view/add_funds_amount_screen.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_active_screen.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_intro_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/view/fund_requests_list_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/view/request_funds_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/view/select_recipient_screen.dart';
import 'package:revun/app_pages/wallet/widgets/due_breakdown_dialog.dart';
import 'package:revun/app_pages/wallet/withdraw_funds/view/withdraw_amount_screen.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/common_widget/wallet_tutorial_coach.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;

  final GlobalKey _duesKey = GlobalKey();
  final GlobalKey _walletCardKey = GlobalKey();
  final GlobalKey _bannerKey = GlobalKey();
  late final WalletTutorialCoach _walletTutorialCoach;

  static const List<String> _bannerImages = [
    'assets/images/coming_soon_1.png',
    'assets/images/flex_loan.png',
  ];

  final List<_Due> _dues = const [
    _Due(
      amount: 4302.60,
      labelTitle: 'User ID',
      labelValue: '34243243',
      dueDateText: 'Due by Dec 31, 2025',
    ),
  ];

  final double _walletBalance = 2400.00;

  late final List<_TxnGroup> _txnGroups = const [
    _TxnGroup(
      label: 'Today',
      items: [
        _Txn(
          title: 'John D',
          subtitle: 'Rent',
          time: '11:12 AM',
          amount: 2200.00,
          isProperty: false,
          avatarUrl: 'https://i.pravatar.cc/100?u=johnd',
        ),
        _Txn(
          title: '2191 43rd Avenue',
          subtitle: 'Maintenance',
          time: '11:12 AM',
          amount: -450.52,
          isProperty: true,
        ),
      ],
    ),
    _TxnGroup(
      label: 'Yesterday',
      items: [
        _Txn(
          title: '105 - 3440 Yonge St.',
          subtitle: '',
          time: '',
          amount: -249.00,
          isProperty: true,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _walletTutorialCoach = WalletTutorialCoach(
      duesKey: _duesKey,
      walletCardKey: _walletCardKey,
      bannerKey: _bannerKey,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _walletTutorialCoach.show(context);
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _openDueBreakdown() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder:
          (_) => DueBreakdownDialog(
            title: AppLocalizations.of(context).walletDueBreakdown,
            rows: [
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletPreviousDue,
                amount: 2000.00,
                onInfoTap: () => _openPreviousDueBreakdown(),
              ),
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletRentDec2025,
                amount: 2000.00,
              ),
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletParkingDec2025,
                amount: 130.00,
              ),
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletWaterBill,
                amount: 150.00,
              ),
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletLateFee,
                amount: 20.00,
              ),
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletTaxHst13,
                amount: 2.60,
              ),
            ],
            totalLabel: AppLocalizations.of(context).walletTotalDue,
            totalAmount: 4302.60,
          ),
    );
  }

  static const String _paymentFlowRoute = 'wallet_payment_flow';
  static const String _walletRoute = '/wallet_page';

  PaymentSuccessCallback get _exitPaymentFlow => ({
    required double paidAmount,
    required List<BreakdownItem> breakdown,
    required String paymentMethod,
  }) {
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == _walletRoute);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => TransactionDetails(
              status: TxnDetailStatus.paid,
              amount: paidAmount,
              breakdown: breakdown,
              paymentMethod: paymentMethod,
            ),
      ),
    );
  };

  void _onAddFunds() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'add_funds_flow'),
        builder: (_) => const AddFundsAmountScreen(),
      ),
    );
  }

  void _onWithdraw() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'withdraw_flow'),
        builder: (_) => WithdrawAmountScreen(walletBalance: _walletBalance),
      ),
    );
  }

  void _onRequestFunds() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => const SelectRecipientScreen(mode: RecipientFlowMode.request),
      ),
    );
  }

  bool get _autoPayEnabled =>
      PreferencesManager.getBool(PreferencesKeys.autoPayEnabled);

  Future<void> _onAutoPayTap() async {
    final wasEnabled = _autoPayEnabled;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                wasEnabled
                    ? const AutoPayActiveScreen()
                    : const AutoPayIntroScreen(),
      ),
    );
    if (!mounted) return;
    final isEnabled = _autoPayEnabled;
    if (wasEnabled && !isEnabled) {
      ShowAppMessage.showToast(AppLocalizations.of(context).walletAutoPayDisabled);
    }
    setState(() {});
  }

  void _onSendFunds() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => const SelectRecipientScreen(mode: RecipientFlowMode.send),
      ),
    );
  }

  void _onPayNow() {
    if (_dues.isEmpty) return;
    final due = _dues.first;
    final l10n = AppLocalizations.of(context);
    final items = [
      PayableItem(
        id: 'previous-due',
        label: l10n.walletPreviousDue,
        originalAmount: 2000.00,
      ),
      PayableItem(
        id: 'rent-dec-2025',
        label: l10n.walletRentDec2025,
        originalAmount: 2000.00,
      ),
      PayableItem(
        id: 'parking-dec-2025',
        label: l10n.walletParkingDec2025,
        originalAmount: 130.00,
      ),
      PayableItem(
        id: 'water-bill',
        label: l10n.walletWaterBill,
        originalAmount: 150.00,
      ),
      PayableItem(
        id: 'late-fee',
        label: l10n.walletLateFee,
        originalAmount: 20.00,
      ),
      // Tax is auto-calculated (13% HST) on the payment screen; not selectable.
      PayableItem(
        id: 'tax-hst',
        label: l10n.walletTaxHst13,
        originalAmount: 0.0,
        selectable: false,
      ),
    ];
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: _paymentFlowRoute),
        builder:
            (_) => PaymentScreen(
              items: items,
              postedAt: DateTime.now(),
              walletBalance: _walletBalance,
              dueDate: due.dueDateText.replaceFirst('Due by ', ''),
              onComplete: _exitPaymentFlow,
            ),
      ),
    );
  }

  void _openPreviousDueBreakdown() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder:
          (_) => DueBreakdownDialog(
            title: AppLocalizations.of(context).walletPreviousDueBreakdown,
            rows: [
              DueBreakdownRow(
                label: AppLocalizations.of(context).walletRentDec2025,
                amount: 2000.00,
              ),
            ],
            totalLabel: AppLocalizations.of(context).walletTotalPreviousDue,
            totalAmount: 2000.00,
          ),
    );
  }

  Future<void> _showWalletMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          button.size.bottomLeft(Offset.zero),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: Colors.white,
      elevation: 1,
      constraints: BoxConstraints(maxWidth: 195.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
        side: BorderSide(color: AppColors.fieldBorderColor),
      ),
      items: [
        PopupMenuItem<String>(
          value: 'fund_requests',
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: _menuRow(
            iconSvg:
                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.0725 10.8991C17.7046 9.99045 18.0862 8.93135 18.1789 7.82837C18.2716 6.72539 18.072 5.61747 17.6004 4.61611C17.1287 3.61475 16.4016 2.7553 15.4922 2.12426C14.5828 1.49323 13.5232 1.11288 12.42 1.02151C11.3169 0.930134 10.2091 1.13095 9.20824 1.60376C8.20738 2.07656 7.34874 2.80466 6.71874 3.71476C6.08874 4.62487 5.70962 5.68487 5.61953 6.78806C5.52945 7.89125 5.73159 8.99871 6.2056 9.99895" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.9009 4.59836C10.9062 4.59836 10.1006 5.20324 10.1006 5.94853C10.1006 6.69383 10.9062 7.29871 11.9009 7.29871C12.8956 7.29871 13.7013 7.90359 13.7013 8.64888C13.7013 9.39418 12.8956 9.99906 11.9009 9.99906M11.9009 4.59836C12.6841 4.59836 13.352 4.97371 13.5986 5.49848M11.9009 4.59836V3.69824M11.9009 9.99906C11.1178 9.99906 10.4499 9.62371 10.2032 9.09894M11.9009 9.99906V10.8992" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
<path d="M2 11.7988H4.15591C4.42056 11.7988 4.68161 11.8582 4.91835 11.9735L6.7565 12.8628C6.99324 12.9771 7.25429 13.0365 7.51984 13.0365H8.45782C9.36519 13.0365 10.1015 13.7485 10.1015 14.627C10.1015 14.663 10.0772 14.6936 10.0421 14.7035L7.75479 15.3363C7.34436 15.4497 6.90671 15.41 6.52335 15.2247L4.55828 14.2741M10.1015 14.0491L14.236 12.7791C14.596 12.6686 14.9816 12.6747 15.3379 12.7964C15.6941 12.9181 16.0029 13.1493 16.22 13.4568C16.5522 13.9159 16.4171 14.5748 15.9328 14.8538L9.16805 18.7576C8.95653 18.88 8.7223 18.958 8.47964 18.987C8.23698 19.0159 7.99096 18.9952 7.75659 18.926L2 17.2175" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            label: AppLocalizations.of(context).walletFundRequests,
          ),
        ),
        PopupMenuItem<String>(
          value: 'get_help',
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: _menuRow(
            iconSvg:
                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.33366 9.58333L2.92949 9.68417C2.56893 9.77429 2.24883 9.98235 2.02008 10.2753C1.79133 10.5682 1.66705 10.9292 1.66699 11.3008V12.865C1.66705 13.2367 1.79133 13.5976 2.02008 13.8906C2.24883 14.1835 2.56893 14.3915 2.92949 14.4817L4.37949 14.8442C4.45317 14.8625 4.53006 14.8638 4.60433 14.848C4.6786 14.8323 4.7483 14.7998 4.80814 14.753C4.86797 14.7063 4.91638 14.6465 4.94968 14.5783C4.98298 14.51 5.0003 14.4351 5.00033 14.3592V9.80667C5.00033 9.73064 4.983 9.65562 4.94965 9.58731C4.9163 9.51899 4.86782 9.45918 4.80788 9.41242C4.74794 9.36566 4.67813 9.33318 4.60375 9.31745C4.52938 9.30173 4.45239 9.30317 4.37866 9.32167L3.33366 9.58333ZM3.33366 9.58333V9.16667C3.33366 7.39856 4.03604 5.70286 5.28628 4.45262C6.53652 3.20238 8.23222 2.5 10.0003 2.5C11.7684 2.5 13.4641 3.20238 14.7144 4.45262C15.9646 5.70286 16.667 7.39856 16.667 9.16667V9.58333M16.667 14.5833L15.6212 14.8442C15.5475 14.8625 15.4706 14.8638 15.3963 14.848C15.322 14.8323 15.2523 14.7998 15.1925 14.753C15.1327 14.7063 15.0843 14.6465 15.051 14.5783C15.0177 14.51 15.0004 14.4351 15.0003 14.3592V9.80667C15.0004 9.73073 15.0177 9.65581 15.051 9.58757C15.0843 9.51933 15.1327 9.45957 15.1925 9.41283C15.2523 9.36608 15.322 9.33358 15.3963 9.31778C15.4706 9.30199 15.5475 9.30332 15.6212 9.32167L16.667 9.58333L17.0712 9.68417C17.4317 9.77429 17.7518 9.98235 17.9806 10.2753C18.2093 10.5682 18.3336 10.9292 18.3337 11.3008V12.865C18.3336 13.2367 18.2093 13.5976 17.9806 13.8906C17.7518 14.1835 17.4317 14.3915 17.0712 14.4817L16.667 14.5833ZM16.667 14.5833V15.4167C16.667 15.8587 16.4914 16.2826 16.1788 16.5952C15.8663 16.9077 15.4424 17.0833 15.0003 17.0833H12.5003M12.5003 17.0833C12.5003 16.7518 12.3686 16.4339 12.1342 16.1994C11.8998 15.965 11.5818 15.8333 11.2503 15.8333H8.75033C8.4188 15.8333 8.10086 15.965 7.86644 16.1994C7.63202 16.4339 7.50033 16.7518 7.50033 17.0833C7.50033 17.4149 7.63202 17.7328 7.86644 17.9672C8.10086 18.2016 8.4188 18.3333 8.75033 18.3333H11.2503C11.5818 18.3333 11.8998 18.2016 12.1342 17.9672C12.3686 17.7328 12.5003 17.4149 12.5003 17.0833Z" stroke="#001D3D" stroke-width="1.25"/>
</svg>''',
            label: AppLocalizations.of(context).walletGetHelp,
          ),
        ),
      ],
    );
    if (!mounted) return;
    switch (selected) {
      case 'fund_requests':
        Navigator.push(
          this.context,
          MaterialPageRoute(builder: (_) => const FundRequestsListScreen()),
        );
        break;
      case 'get_help':
        ShowAppMessage.showToast(
          AppLocalizations.of(this.context).walletHelpComingSoon,
        );
        break;
    }
  }

  Widget _menuRow({required String iconSvg, required String label}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SvgPicture.string(iconSvg, width: 20.w, height: 20.w),
      8.horizontalSpace,
      Text(label, style: AppTextStyleSU.regular16(AppColors.primaryText)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).walletMyFinances,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Builder(
              builder:
                  (btnContext) => IconButton(
                    icon: Icon(
                      Icons.more_vert,
                      color: AppColors.primaryText,
                      size: 22.r,
                    ),
                    onPressed: () => _showWalletMenu(btnContext),
                  ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildWalletDuesTab(),
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: const TransactionView(embedded: true),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: const MyInvestmentsTab(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.walletTabWalletDues,
      l10n.walletTabMyStays,
      l10n.walletTabMyInvestments,
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        height: 40.h,
        child: TabBar(
          controller: _tabController,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(color: AppColors.primaryText, width: 2.h),
          ),
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.tab,
          labelPadding: EdgeInsets.zero,
          labelColor: AppColors.primaryText,
          unselectedLabelColor: AppColors.secondaryText,
          tabs: List.generate(labels.length, (i) {
            final isActive = _tabController.index == i;
            return Tab(
              child: Text(
                labels[i],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildWalletDuesTab() {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
      children: [
        _dues.isEmpty
            ? KeyedSubtree(key: _duesKey, child: _zeroDuesBlock())
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _duesBlocks(),
            ),
        KeyedSubtree(key: _bannerKey, child: _bannerCarousel()),
        12.verticalSpace,
        _dotIndicator(),
        20.verticalSpace,
        _walletBalanceCard(),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).walletTransactions,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        _searchRow(),
        16.verticalSpace,
        ..._transactionGroups(),
        12.verticalSpace,
        Center(
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
            child: Text(
              AppLocalizations.of(context).walletLoadMore,
              style: AppTextStyleSU.semiBold14(AppColors.secondaryText),
            ),
          ),
        ),
      ],
    );
  }

  Widget _zeroDuesBlock() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppLocalizations.of(context).walletAmountDue,
        style: AppTextStyleSU.regular14(AppColors.secondaryText),
      ),
      6.verticalSpace,
      Text('\$0.00', style: AppTextStyleSU.semiBold(AppColors.lightText, 32)),
    ],
  );

  List<Widget> _duesBlocks() {
    final widgets = <Widget>[];
    for (var i = 0; i < _dues.length; i++) {
      if (i > 0) widgets.add(20.verticalSpace);
      widgets.add(_singleDueBlock(_dues[i], addCoachMarkKey: i == 0));
    }
    return widgets;
  }

  Widget _singleDueBlock(_Due due, {required bool addCoachMarkKey}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          KeyedSubtree(
            key: addCoachMarkKey ? _duesKey : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).walletAmountDue,
                  style: AppTextStyleSU.regular14(AppColors.secondaryText),
                ),
                12.verticalSpace,
                Row(
                  children: [
                    Text(
                      _formatCurrency(due.amount),
                      style: AppTextStyleSU.regular32(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    GestureDetector(
                      onTap: () => _openDueBreakdown(),
                      child: SvgPicture.string(
                        '''<svg width="19" height="19" viewBox="0 0 19 19" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.08333 12.4167V9.08333M9.08333 5.75H9.09167M17.4167 9.08333C17.4167 13.6857 13.6857 17.4167 9.08333 17.4167C4.48096 17.4167 0.75 13.6857 0.75 9.08333C0.75 4.48096 4.48096 0.75 9.08333 0.75C13.6857 0.75 17.4167 4.48096 17.4167 9.08333Z" stroke="#6B7280" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${due.labelTitle} ',
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
                TextSpan(
                  text: due.labelValue,
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ],
      ),
      10.verticalSpace,
      Text(
        due.dueDateText,
        style: AppTextStyleSU.regular13(AppColors.subTextColor),
      ),
      if (_autoPayEnabled) ...[
        12.verticalSpace,
        Row(
          children: [
            Icon(
              Icons.check_circle,
              size: 16.r,
              color: const Color(0xFF5EA500),
            ),
            8.horizontalSpace,
            Text(
              AppLocalizations.of(context).walletAutoPayEnabled,
              style: AppTextStyleSU.regular14(AppColors.secondaryText),
            ),
          ],
        ),
      ] else ...[
        24.verticalSpace,
        _payNowButton(),
      ],
      32.verticalSpace,
    ],
  );

  Widget _payNowButton() => AppCommonButton(
    width: double.infinity,
    text: AppLocalizations.of(context).walletPayNow,
    onPressed: _onPayNow,
  );

  Widget _bannerCarousel() => SizedBox(
    height: 177.h,
    child: PageView.builder(
      controller: _bannerController,
      itemCount: _bannerImages.length,
      onPageChanged: (i) => setState(() => _bannerIndex = i),
      itemBuilder:
          (_, i) => GestureDetector(
            onTap: () {
              if (i == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => LoanDashboardScreen(
                          leaseEndDate: DateTime.now().add(
                            const Duration(days: 90),
                          ),
                        ),
                  ),
                );
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.asset(
                _bannerImages[i],
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
    ),
  );

  Widget _dotIndicator() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(_bannerImages.length, (i) {
      final active = i == _bannerIndex;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            color:
                active ? AppColors.primaryText : AppColors.disableButtonColor,
            shape: BoxShape.circle,
          ),
        ),
      );
    }),
  );

  Widget _walletBalanceCard() => Container(
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: AppColors.fieldBorderColor, width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KeyedSubtree(
          key: _walletCardKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context).walletBalance,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  Text(
                    _formatCurrency(_walletBalance),
                    style: AppTextStyleSU.regular24(AppColors.primaryText),
                  ),
                ],
              ),
              24.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _onRequestFunds,
                    child: _actionIcon(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.0026 12.0096C14.5293 12.0096 13.3359 12.9056 13.3359 14.0096C13.3359 15.1149 14.5293 16.0096 16.0026 16.0096C17.4759 16.0096 18.6693 16.9056 18.6693 18.0096C18.6693 19.1149 17.4746 20.0096 16.0026 20.0096M16.0026 12.0096C17.1626 12.0096 18.1519 12.5656 18.5173 13.3429M16.0026 12.0096V10.6763M16.0026 20.0096C14.8426 20.0096 13.8533 19.4536 13.4879 18.6763M16.0026 20.0096V21.3429" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M17.3335 3.34277H16.0002C10.0295 3.34277 7.04283 3.34277 5.18816 5.19744C3.3335 7.05211 3.3335 10.0374 3.3335 16.0108C3.3335 21.9801 3.3335 24.9668 5.18816 26.8214C7.04283 28.6761 10.0282 28.6761 16.0002 28.6761C21.9708 28.6761 24.9575 28.6761 26.8122 26.8214C28.6668 24.9668 28.6668 21.9814 28.6668 16.0094V14.6761" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M28.651 3.32422L23.0844 8.89355M21.9844 4.01889L22.143 8.14022C22.143 9.11222 22.723 9.71755 23.779 9.79355L27.9444 9.98955" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      AppLocalizations.of(context).walletActionRequest,
                    ),
                  ),
                  GestureDetector(
                    onTap: _onSendFunds,
                    child: _actionIcon(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.0002 12.0033C14.5268 12.0033 13.3335 12.8993 13.3335 14.0033C13.3335 15.1073 14.5268 16.0033 16.0002 16.0033C17.4735 16.0033 18.6668 16.8993 18.6668 18.0033C18.6668 19.1073 17.4722 20.0033 16.0002 20.0033M16.0002 12.0033C17.1602 12.0033 18.1495 12.5593 18.5148 13.3366M16.0002 12.0033V10.6699M16.0002 20.0033C14.8402 20.0033 13.8508 19.4473 13.4855 18.6699M16.0002 20.0033V21.3366" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.0002 3.3347H16.0002C10.0295 3.3347 7.04283 3.3347 5.18816 5.18936C3.3335 7.04403 3.3335 10.0294 3.3335 16.0014C3.3335 21.972 3.3335 24.9574 5.18816 26.8134C7.04283 28.6667 10.0282 28.6667 16.0002 28.6667C21.9708 28.6667 24.9575 28.6667 26.8122 26.812C28.6668 24.9574 28.6668 21.9734 28.6668 16V14M22.0002 9.9987L27.5682 4.42803M28.6668 9.3027L28.5095 5.18136C28.5095 4.20936 27.9295 3.60403 26.8722 3.52803L22.7068 3.33203" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      AppLocalizations.of(context).walletActionSend,
                    ),
                  ),
                  GestureDetector(
                    onTap: _onWithdraw,
                    child: _actionIcon(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18.0392 11.1356C17.2759 11.6798 16.3419 11.9998 15.3332 11.9998C12.7558 11.9998 10.6665 9.9105 10.6665 7.33317C10.6665 4.75584 12.7558 2.6665 15.3332 2.6665C17.0038 2.6665 18.4694 3.54439 19.2938 4.86403M7.99984 26.7827H11.4802C11.934 26.7827 12.385 26.8367 12.8249 26.9447L16.5024 27.8383C17.3003 28.0327 18.1315 28.0516 18.9378 27.895L23.0038 27.104C24.0779 26.8947 25.0659 26.3804 25.8403 25.6272L28.717 22.8288C29.5385 22.031 29.5385 20.7364 28.717 19.9373C27.9774 19.2177 26.8061 19.1368 25.9693 19.7469L22.6166 22.193C22.1365 22.544 21.5523 22.7329 20.9514 22.7329H17.7138L19.7746 22.7329C20.9361 22.7329 21.877 21.8176 21.877 20.6877V20.2787C21.877 19.3405 21.2206 18.5225 20.2853 18.2957L17.1046 17.5222C16.587 17.3966 16.0569 17.3332 15.524 17.3332C14.2376 17.3332 11.909 18.3983 11.909 18.3983L7.99984 20.033M26.6665 8.6665C26.6665 11.2438 24.5772 13.3332 21.9998 13.3332C19.4225 13.3332 17.3332 11.2438 17.3332 8.6665C17.3332 6.08917 19.4225 3.99984 21.9998 3.99984C24.5772 3.99984 26.6665 6.08917 26.6665 8.6665ZM2.6665 19.4665L2.6665 27.1998C2.6665 27.9466 2.6665 28.3199 2.81183 28.6052C2.93966 28.856 3.14363 29.06 3.39452 29.1878C3.67973 29.3332 4.0531 29.3332 4.79984 29.3332H5.8665C6.61324 29.3332 6.98661 29.3332 7.27182 29.1878C7.52271 29.06 7.72668 28.856 7.85451 28.6052C7.99984 28.3199 7.99984 27.9466 7.99984 27.1998V19.4665C7.99984 18.7198 7.99984 18.3464 7.85451 18.0612C7.72668 17.8103 7.52271 17.6063 7.27182 17.4785C6.98661 17.3332 6.61324 17.3332 5.8665 17.3332L4.79984 17.3332C4.0531 17.3332 3.67973 17.3332 3.39452 17.4785C3.14363 17.6063 2.93966 17.8103 2.81183 18.0612C2.6665 18.3464 2.6665 18.7198 2.6665 19.4665Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      AppLocalizations.of(context).walletActionWithdraw,
                    ),
                  ),
                  GestureDetector(
                    onTap: _onAddFunds,
                    child: _actionIcon(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M26.6667 11.6434H4M4 16.0508H8.01957C8.63178 16.0508 8.93789 16.0508 9.23389 16.1021C9.49661 16.1476 9.75291 16.2231 9.99749 16.3269C10.273 16.4438 10.5277 16.6089 11.0371 16.9391L11.6962 17.3662C12.2056 17.6964 12.4603 17.8615 12.7358 17.9784C12.9804 18.0822 13.2367 18.1577 13.4994 18.2032C13.7954 18.2545 14.1015 18.2545 14.7138 18.2545H15.9529C16.5651 18.2545 16.8712 18.2545 17.1672 18.2032C17.4299 18.1577 17.6862 18.0822 17.9308 17.9784C18.2064 17.8615 18.4611 17.6964 18.9705 17.3662L19.6295 16.9391C20.1389 16.6089 20.3936 16.4438 20.6692 16.3269C20.9138 16.2231 21.1701 16.1476 21.4328 16.1021C21.7288 16.0508 22.0349 16.0508 22.6471 16.0508H26.6667V10.211C26.6667 8.9768 26.6667 8.3597 26.4196 7.8883C26.2023 7.47365 25.8555 7.13653 25.429 6.92525C24.9442 6.68506 24.3095 6.68506 23.04 6.68506L7.62667 6.68506C6.35721 6.68506 5.72249 6.68506 5.23762 6.92525C4.81112 7.13652 4.46437 7.47365 4.24705 7.8883C4 8.3597 4 8.97679 4 10.211L4 20.7888C4 22.0229 4 22.64 4.24705 23.1114C4.46436 23.5261 4.81112 23.8632 5.23762 24.0745C5.72249 24.3147 6.35721 24.3147 7.62667 24.3147H18.1411" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.6665 20V28M22.6665 24H30.6665" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      AppLocalizations.of(context).walletActionAdd,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        24.verticalSpace,
        InkWell(
          onTap: _onAutoPayTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context).walletAutoPay,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.primaryText,
                  size: 22.r,
                ),
              ],
            ),
          ),
        ),
        12.verticalSpace,
        Text(
          AppLocalizations.of(context).walletDescription,
          textAlign: TextAlign.center,
          style: AppTextStyleSU.regular14(
            AppColors.secondaryText,
            textHeight: 1.5,
          ),
        ),
      ],
    ),
  );

  Widget _actionIcon(String icon, String label) => Column(
    children: [
      Container(
        width: 64.w,
        height: 64.w,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lightGrayBorderColor),
        ),
        child: SvgPicture.string(icon),
      ),
      8.verticalSpace,
      Text(label, style: AppTextStyleSU.regular16(AppColors.primaryText)),
    ],
  );

  Widget _searchRow() => Row(
    children: [
      Expanded(
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: AppColors.selectedBGColor,
            borderRadius: BorderRadius.circular(40.r),
          ),
          child: Row(
            children: [
              SvgPicture.string(
                '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              8.horizontalSpace,
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).search,
                    hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      12.horizontalSpace,
      Container(
        width: 48.w,
        height: 48.w,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.selectedBGColor,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: SvgPicture.string(
          '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.25 12.0001L8.895 12.0001M4.534 12.0001H2.75M4.534 12.0001C4.534 12.5783 4.76368 13.1328 5.17251 13.5416C5.58134 13.9504 6.13583 14.1801 6.714 14.1801C7.29217 14.1801 7.84666 13.9504 8.25549 13.5416C8.66432 13.1328 8.894 12.5783 8.894 12.0001C8.894 11.4219 8.66432 10.8674 8.25549 10.4586C7.84666 10.0498 7.29217 9.82011 6.714 9.82011C6.13583 9.82011 5.58134 10.0498 5.17251 10.4586C4.76368 10.8674 4.534 11.4219 4.534 12.0001ZM21.25 5.39311H15.502M15.502 5.39311C15.502 4.8148 15.2718 4.25969 14.8628 3.85076C14.4539 3.44184 13.8993 3.21211 13.321 3.21211C12.7428 3.21211 12.1883 3.44279 11.7795 3.85162C11.3707 4.26045 11.141 4.81494 11.141 5.39311M15.502 5.39311C15.502 5.97141 15.2718 6.52553 14.8628 6.93446C14.4539 7.34338 13.8993 7.57311 13.321 7.57311C12.7428 7.57311 12.1883 7.34343 11.7795 6.9346C11.3707 6.52577 11.141 5.97128 11.141 5.39311M11.141 5.39311L2.75 5.39311M21.25 18.6071L18.145 18.6071M13.784 18.6071H2.75M13.784 18.6071C13.784 19.1853 14.0137 19.7398 14.4225 20.1486C14.8313 20.5574 15.3858 20.7871 15.964 20.7871C16.2503 20.7871 16.5338 20.7307 16.7983 20.6212C17.0627 20.5116 17.3031 20.351 17.5055 20.1486C17.7079 19.9462 17.8685 19.7058 17.9781 19.4414C18.0876 19.1769 18.144 18.8934 18.144 18.6071C18.144 18.3208 18.0876 18.0373 17.9781 17.7729C17.8685 17.5084 17.7079 17.268 17.5055 17.0656C17.3031 16.8632 17.0627 16.7026 16.7983 16.5931C16.5338 16.4835 16.2503 16.4271 15.964 16.4271C15.3858 16.4271 14.8313 16.6568 14.4225 17.0656C14.0137 17.4744 13.784 18.0289 13.784 18.6071Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round"/>
</svg>
''',
        ),
      ),
    ],
  );

  List<Widget> _transactionGroups() {
    final widgets = <Widget>[];
    for (var g = 0; g < _txnGroups.length; g++) {
      final group = _txnGroups[g];
      if (g > 0) widgets.add(16.verticalSpace);
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            group.label,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
        ),
      );
      for (var i = 0; i < group.items.length; i++) {
        if (i > 0) widgets.add(12.verticalSpace);
        widgets.add(_transactionTile(group.items[i]));
      }
    }
    return widgets;
  }

  Widget _transactionTile(_Txn txn) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.backButtonBGColor,
          ),
          clipBehavior: Clip.antiAlias,
          child:
              txn.avatarUrl != null
                  ? Image.network(
                    txn.avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Icon(
                          txn.isProperty ? Icons.home_outlined : Icons.person,
                          color: AppColors.subTextColor,
                          size: 22.r,
                        ),
                  )
                  : Icon(
                    txn.isProperty ? Icons.home_outlined : Icons.person,
                    color: AppColors.subTextColor,
                    size: 22.r,
                  ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      txn.title,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                  ),
                  8.horizontalSpace,
                  Text(
                    _formatSignedCurrency(txn.amount),
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  4.horizontalSpace,
                  Icon(
                    Icons.chevron_right,
                    color: AppColors.primaryText,
                    size: 20.r,
                  ),
                ],
              ),
              if (txn.subtitle.isNotEmpty || txn.time.isNotEmpty) ...[
                4.verticalSpace,
                Text.rich(
                  TextSpan(
                    children: [
                      if (txn.subtitle.isNotEmpty)
                        TextSpan(
                          text: txn.subtitle,
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                      if (txn.subtitle.isNotEmpty && txn.time.isNotEmpty)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 9),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Color(0xFFBEC2CC),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      if (txn.time.isNotEmpty)
                        TextSpan(
                          text: txn.time,
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  String _formatCurrency(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return '\$$intGrouped.${parts[1]}';
  }

  String _formatSignedCurrency(double v) {
    final formatted = _formatCurrency(v.abs());
    return v < 0 ? '-$formatted' : formatted;
  }
}

class _Due {
  final double amount;
  final String labelTitle;
  final String labelValue;
  final String dueDateText;

  const _Due({
    required this.amount,
    required this.labelTitle,
    required this.labelValue,
    required this.dueDateText,
  });
}

class _Txn {
  final String title;
  final String subtitle;
  final String time;
  final double amount;
  final bool isProperty;
  final String? avatarUrl;

  const _Txn({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.amount,
    required this.isProperty,
    this.avatarUrl,
  });
}

class _TxnGroup {
  final String label;
  final List<_Txn> items;

  const _TxnGroup({required this.label, required this.items});
}
