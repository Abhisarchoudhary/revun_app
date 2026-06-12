import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/app_pages/chat/widgets/chat/custom_attachments/custom_attachment_types.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_recipient.dart';
import 'package:revun/app_pages/wallet/request_funds/view/select_payment_method_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/amount_numpad.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/quit_fund_request_dialog.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/wallet_user_agreement_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

enum RecipientFlowMode { request, send }

enum _InputMode { idle, numpad, keyboard }

class RequestFundsScreen extends StatefulWidget {
  final RequestRecipient recipient;
  final double? initialAmount;
  final String? initialReason;
  final RecipientFlowMode mode;
  final bool isInvitee;
  final bool autoPay;

  const RequestFundsScreen({
    super.key,
    required this.recipient,
    this.initialAmount,
    this.initialReason,
    this.mode = RecipientFlowMode.request,
    this.isInvitee = false,
    this.autoPay = false,
  });

  bool get _isSend => mode == RecipientFlowMode.send;

  @override
  State<RequestFundsScreen> createState() => _RequestFundsScreenState();
}

class _RequestFundsScreenState extends State<RequestFundsScreen> {
  static const int _reasonMaxChars = 140;

  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocus = FocusNode();

  String _amountRaw = '';
  _InputMode _mode = _InputMode.numpad;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _reasonFocus.addListener(_onReasonFocusChanged);
    _reasonController.addListener(() => setState(() {}));
    if (widget.initialAmount != null && widget.initialAmount! > 0) {
      final v = widget.initialAmount!;
      _amountRaw =
          v == v.truncateToDouble() ? v.toInt().toString() : v.toString();
      _mode = _InputMode.idle;
    }
    if (widget.initialReason != null && widget.initialReason!.isNotEmpty) {
      _reasonController.text = widget.initialReason!;
    }
  }

  @override
  void dispose() {
    _reasonFocus.removeListener(_onReasonFocusChanged);
    _reasonController.dispose();
    _reasonFocus.dispose();
    super.dispose();
  }

  void _onReasonFocusChanged() {
    if (_reasonFocus.hasFocus && _mode != _InputMode.keyboard) {
      setState(() => _mode = _InputMode.keyboard);
    } else if (!_reasonFocus.hasFocus && _mode == _InputMode.keyboard) {
      setState(() => _mode = _InputMode.idle);
    }
  }

  double get _amount {
    if (_amountRaw.isEmpty) return 0;
    return double.tryParse(_amountRaw) ?? 0;
  }

  bool get _canSubmit => _amount > 0 && !_submitting;

  void _onKey(String key) {
    setState(() {
      if (key == '.') {
        if (_amountRaw.contains('.')) return;
        _amountRaw = _amountRaw.isEmpty ? '0.' : '$_amountRaw.';
        return;
      }
      if (_amountRaw.contains('.')) {
        final decimals = _amountRaw.split('.')[1];
        if (decimals.length >= 2) return;
      }
      if (_amountRaw == '0' || _amountRaw.isEmpty) {
        _amountRaw = key == '0' && _amountRaw == '0' ? '0' : key;
        if (_amountRaw == '0' && key != '0') _amountRaw = key;
      } else {
        _amountRaw = '$_amountRaw$key';
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountRaw.isEmpty) return;
      _amountRaw = _amountRaw.substring(0, _amountRaw.length - 1);
    });
  }

  void _openNumpad() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _mode = _InputMode.numpad);
  }

  void _dismissAll() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _mode = _InputMode.idle);
  }

  String _formatAmount() {
    if (_amountRaw.isEmpty) return '0';
    final parts = _amountRaw.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return parts.length > 1 ? '$intGrouped.${parts[1]}' : intGrouped;
  }

  Future<void> _onSubmit() async {
    if (!_canSubmit) return;
    _dismissAll();
    final agreed = await WalletUserAgreementDialog.show(context);
    if (agreed != true || !mounted) return;
    if (widget._isSend) {
      final method = await SelectPaymentMethodScreen.show(context);
      if (method == null || !mounted) return;
    }
    await _openChat();
  }

  Future<void> _openChat() async {
    setState(() => _submitting = true);
    try {
      final chatState = context.read<ChatCubit>().state;
      if (!chatState.isConnected || chatState.client == null) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).requestFundsChatNotConnected,
        );
        return;
      }
      final response = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: widget.recipient.id,
        otherUserType: 'user',
      );
      if (response == null || response.data == null) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).requestFundsFailedToOpenChat,
        );
        return;
      }
      final channelData = response.data!;
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();
      if (!mounted) return;
      final reason = _reasonController.text.trim();
      final isSend = widget.mode == RecipientFlowMode.send;
      final String statusName;
      if (widget.isInvitee) {
        statusName = RequestFundStatus.inProcess.name;
      } else if (isSend) {
        statusName = RequestFundStatus.paid.name;
      } else {
        statusName = RequestFundStatus.pending.name;
      }
      await channel.sendMessage(
        Message(
          attachments: [
            CustomAttachmentBuilder.createFundRequestAttachment(
              amount: _amount,
              status: statusName,
              recipientName: widget.recipient.name,
              reason: reason.isEmpty ? null : reason,
              recipientAvatarUrl: widget.recipient.avatarUrl,
              postedAt: DateTime.now(),
              autoPay: widget.isInvitee && widget.autoPay,
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => StreamChat(
                client: client,
                child: StreamChannel(
                  channel: channel,
                  child: const ChannelPage(),
                ),
              ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).requestFundsFailedToOpenChat,
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<bool> _confirmQuit() async {
    _dismissAll();

    ///don't show save request dialog for send fund flow
    if (widget.mode == RecipientFlowMode.send) return true;

    final result = await QuitFundRequestDialog.show(context);
    if (result == null || !result.quit) return false;
    if (result.saveDraft) {
      // saveDraft hook for future persistence; currently a no-op.
      ShowAppMessage.showToast(
        AppLocalizations.of(context).requestFundsRequestSaved,
      );
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldQuit = await _confirmQuit();
        if (shouldQuit && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        appBar: CommonAppbar(
          title:
              widget._isSend
                  ? AppLocalizations.of(context).requestFundsSendFunds
                  : AppLocalizations.of(context).requestFundsRequestFunds,
          onBackPressed: () async {
            final shouldQuit = await _confirmQuit();
            if (shouldQuit && mounted) Navigator.of(context).pop();
          },
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismissAll,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 30.h, 16.w, 16.h),
                  children: [
                    _recipientRow(),
                    40.verticalSpace,
                    _amountSection(),
                    56.verticalSpace,
                    _reasonSection(),
                  ],
                ),
              ),
              _bottomArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recipientRow() => Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      children: [
        Text(
          widget._isSend
              ? AppLocalizations.of(context).requestFundsSendTo
              : AppLocalizations.of(context).requestFundsRequestFrom,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        const Spacer(),
        _avatar(widget.recipient, size: 32),
        8.horizontalSpace,
        Text(
          widget.recipient.name,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    ),
  );

  Widget _amountSection() => Column(
    children: [
      Center(
        child: Text(
          AppLocalizations.of(context).requestFundsEnterAmount,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
      ),
      12.verticalSpace,
      GestureDetector(
        onTap: _openNumpad,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    width: 2,
                    color: AppColors.lightGrayBorderColor,
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(8, 32, 30, 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '\$',
                    style: AppTextStyleSU.regular24(AppColors.lightText),
                  ),
                  8.horizontalSpace,
                  Text(
                    _formatAmount(),
                    style: AppTextStyleSU.semiBold(
                      AppColors.newPrimaryColor,
                      40,
                    ),
                  ),
                  if (_mode == _InputMode.numpad)
                    Container(
                      margin: EdgeInsets.only(left: 2.w),
                      width: 2.w,
                      height: 32.h,
                      color: AppColors.primaryColor,
                    ),
                ],
              ),
            ),
            12.verticalSpace,
          ],
        ),
      ),
      12.verticalSpace,
      if (!widget._isSend)
        Text(
          AppLocalizations.of(context).requestFundsAmountAddedToWallet,
          textAlign: TextAlign.center,
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
        ),
    ],
  );

  Widget _reasonSection() {
    final length = _reasonController.text.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).requestFundsReasonLabel,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        8.verticalSpace,
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          alignment: Alignment.centerLeft,
          child: TextField(
            controller: _reasonController,
            focusNode: _reasonFocus,
            maxLength: _reasonMaxChars,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).requestFundsReasonHint,
              hintStyle: AppTextStyleSU.regular16(AppColors.textPlaceholder),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              isCollapsed: true,
              counterText: '',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _dismissAll(),
          ),
        ),
        6.verticalSpace,
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Text(
            '$length/$_reasonMaxChars characters',
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
      ],
    );
  }

  Widget _bottomArea() {
    switch (_mode) {
      case _InputMode.numpad:
        return AmountNumpad(onKey: _onKey, onBackspace: _onBackspace);
      case _InputMode.keyboard:
        return KeyboardToolbar(focusNodes: [_reasonFocus], onDone: _dismissAll);
      case _InputMode.idle:
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
          child: AppCommonButton(
            width: double.infinity,
            text:
                widget._isSend
                    ? AppLocalizations.of(context).requestFundsPay
                    : AppLocalizations.of(context).requestFundsRequest,
            isDisabled: !_canSubmit,
            isLoading: _submitting,
            onPressed: _onSubmit,
          ),
        );
    }
  }

  Widget _avatar(RequestRecipient r, {required double size}) => Container(
    width: size.w,
    height: size.w,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.backButtonBGColor,
    ),
    clipBehavior: Clip.antiAlias,
    child:
        r.avatarUrl != null
            ? r.avatarUrl?.contains("http") == true
                ? Image.network(
                  r.avatarUrl!,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Icon(
                        Icons.person,
                        color: AppColors.subTextColor,
                        size: (size * 0.55).r,
                      ),
                )
                : Container(
                  height: 120.h,
                  width: 120.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(ImagePath.profileImage1),
                      fit: BoxFit.cover,
                    ),
                  ),
                )
            : Icon(
              Icons.person,
              color: AppColors.subTextColor,
              size: (size * 0.55).r,
            ),
  );
}
