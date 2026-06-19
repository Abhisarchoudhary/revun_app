import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:revun/app_pages/invite_to_tour/scan_qr_view.dart';
import 'package:revun/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:share_plus/share_plus.dart';

import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';

class MyQrCodeView extends StatefulWidget {
  const MyQrCodeView({super.key});

  @override
  State<MyQrCodeView> createState() => _MyQrCodeViewState();
}

class _MyQrCodeViewState extends State<MyQrCodeView> {
  final ValueNotifier<bool> _showToast = ValueNotifier(false);
  Timer? _toastTimer;

  static const String _displayName = 'Beata J';

  /// The current user's Chottu profile deep link
  /// (`https://revun.chottu.link/profile/<userId>`). Null until minted.
  final ValueNotifier<String?> _qrLink = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    final userId = _currentUserId();
    if (userId != null && userId.isNotEmpty) {
      // Carry the display name so the opened tenant profile shows it.
      final query = {'name': _displayName};
      // Canonical link (with name) shown immediately (instant QR + share)...
      _qrLink.value =
          Uri.parse(
            ChottuLinkService.shortLink('profile/$userId'),
          ).replace(queryParameters: query).toString();
      // ...and registered with Chottu in the background (best-effort).
      ChottuLinkService.generateLink(
        path: 'profile/$userId',
        queryParams: query,
      );
    }
  }

  /// Current user's id from the access-token JWT (`sub` claim). The app derives
  /// userId from the token, not a stored pref.
  String? _currentUserId() {
    final token = PreferencesManager.getAccessToken();
    if (token == null || token.isEmpty) return null;
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      payload = payload.padRight((payload.length + 3) & ~3, '=');
      final map =
          jsonDecode(utf8.decode(base64.decode(payload)))
              as Map<String, dynamic>;
      return map['sub']?.toString();
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _showToast.dispose();
    _qrLink.dispose();
    super.dispose();
  }

  void _onResetQrCode() {
    _toastTimer?.cancel();
    _showToast.value = true;
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) _showToast.value = false;
    });
  }

  void _onShareQrCode() {
    final link = _qrLink.value;
    if (link == null || link.isEmpty) return;
    // iOS needs a non-zero source rect for the share popover.
    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: '${AppLocalizations.of(context).qrCodeShareMessage}\n$link',
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  void _onScanQrCode() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => ScanQrView(
              onDetected: (scanContext, code) {
                final userId = ChottuLinkService.profileIdFromUrl(code);
                if (userId != null && userId.isNotEmpty) {
                  // Swap the scanner for the scanned tenant's profile.
                  final name = ChottuLinkService.profileNameFromUrl(code);
                  Navigator.of(scanContext).pushReplacement(
                    MaterialPageRoute(
                      builder:
                          (_) => TenantProfileScreen(
                            profileName:
                                (name != null && name.isNotEmpty)
                                    ? name
                                    : _displayName,
                          ),
                    ),
                  );
                } else {
                  // Not a Revun profile QR — close the scanner.
                  Navigator.of(scanContext).pop();
                }
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).qrCodeMyQrCodeTitle,
        actions: [
          IconButton(
            padding: EdgeInsets.zero,
            onPressed: _onShareQrCode,
            icon: SvgPicture.string(
              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 12V20C4 20.5304 4.21071 21.0391 4.58579 21.4142C4.96086 21.7893 5.46957 22 6 22H18C18.5304 22 19.0391 21.7893 19.4142 21.4142C19.7893 21.0391 20 20.5304 20 20V12M8 6L12 2L16 6M12 2V15" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              width: 24.w,
              height: 24.h,
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
                    child: Column(
                      children: [
                        _buildQrCard(),
                        16.verticalSpace,
                        _buildInstructionSection(),
                      ],
                    ),
                  ),
                ),
                _buildCta(),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 92.h,
              child: ValueListenableBuilder<bool>(
                valueListenable: _showToast,
                builder: (_, visible, __) {
                  return IgnorePointer(
                    ignoring: !visible,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: visible ? 1 : 0,
                      child: _buildToast(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrCard() {
    return Padding(
      padding: EdgeInsets.all(64.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 233,
            height: 233,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: ValueListenableBuilder<String?>(
                    valueListenable: _qrLink,
                    builder: (_, link, __) {
                      if (link == null || link.isEmpty) {
                        return const SizedBox(
                          width: 233,
                          height: 233,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      // High error-correction so the centered avatar overlay
                      // can cover the middle and the code still scans.
                      return QrImageView(
                        data: link,
                        version: QrVersions.auto,
                        size: 233,
                        padding: EdgeInsets.zero,
                        backgroundColor: AppColors.textWhiteColor,
                        errorCorrectionLevel: QrErrorCorrectLevel.H,
                      );
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 64.w,
                    height: 64.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.textWhiteColor,
                      shape: BoxShape.circle,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28.r),
                      child: Image.asset(
                        ImagePath.profileImage2,
                        fit: BoxFit.cover,
                        width: 56.w,
                        height: 56.w,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
          Text(
            _displayName,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryText,
              textHeight: 1.2,
            ).copyWith(letterSpacing: 0.32),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionSection() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context).qrCodePrivacyNote,
            textAlign: TextAlign.center,
            style: AppTextStyleSU.regular16(
              AppColors.textSecondary,
              textHeight: 1.4,
            ).copyWith(letterSpacing: 0.32),
          ),
          8.verticalSpace,
          InkWell(
            onTap: _onResetQrCode,
            child: Container(
              height: 36.h,
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Text(
                AppLocalizations.of(context).qrCodeResetButton,
                textAlign: TextAlign.center,
                style: AppTextStyleSU.bold16(
                  AppColors.primaryColor,
                  textHeight: 1.15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCta() {
    return Container(
      width: double.infinity,
      color: AppColors.textWhiteColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: InkWell(
        onTap: _onScanQrCode,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          height: 42.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primaryColor, width: 1.5),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            AppLocalizations.of(context).qrCodeScanButton,
            textAlign: TextAlign.center,
            style: AppTextStyleSU.bold16(
              AppColors.primaryColor,
              textHeight: 1.15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToast() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 361.w),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      ImagePath.whiteCheckIcon,
                      width: 20.w,
                      height: 20.w,
                      colorFilter: const ColorFilter.mode(
                        AppColors.textWhiteColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    8.horizontalSpace,
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context).qrCodeResetSuccess,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.regular14(
                          AppColors.textWhiteColor,
                          textHeight: 1.3,
                        ).copyWith(letterSpacing: 0.384),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
