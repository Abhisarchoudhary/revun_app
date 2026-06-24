import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:revun/app_pages/invite_to_tour/hole_clipper.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ScanQrView extends StatefulWidget {
  final void Function(BuildContext context, String code)? onDetected;

  const ScanQrView({super.key, this.onDetected});

  @override
  State<ScanQrView> createState() => _ScanQrViewState();
}

class _ScanQrViewState extends State<ScanQrView> {
  bool _showDialog = true;
  bool _detectionHandled = false;
  MobileScannerController cameraController = MobileScannerController();

  @override
  void initState() {
    super.initState();
    // Show the intro dialog on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showDialog) _showScanIntroDialog();
    });
  }

  void _showScanIntroDialog() {
    showDialog(
      context: context,
      barrierColor: AppColors.primaryColor.withOpacity(0.5),
      barrierDismissible: false,
      builder:
          (context) => _ScanQrDialog(
            onScanTap: () {
              Navigator.pop(context);
              setState(() => _showDialog = false);
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteToTourScanQr,
      ),
      body: Stack(
        children: [
          // Camera placeholder
          getCameraView(context),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 326,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Top instruction pill
          Positioned(
            top: 34.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  AppLocalizations.of(context).inviteToTourScanAQrCode,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ),
            ),
          ),
          // Bottom "Show my QR code" button
          Positioned(
            bottom: 42.h,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  constraints: BoxConstraints(maxWidth: 205),
                  height: 50.h,
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context).inviteToTourShowMyQrCode,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget getCameraView(BuildContext ctx) {
    return Stack(
      children: [
        MobileScanner(
          controller: cameraController,
          onDetect: (BarcodeCapture data) {
            if (_detectionHandled || widget.onDetected == null) return;
            final code =
                data.barcodes.isNotEmpty
                    ? (data.barcodes.first.rawValue ?? '')
                    : '';
            _detectionHandled = true;
            cameraController.stop();
            widget.onDetected!(context, code);
          },
          overlayBuilder: (ctx, constraints) {
            return ClipPath(
              clipper: HoleClipper(width: 300, height: 300),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Color(0xFF0C0C0C).withValues(alpha: 0.4),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ScanQrDialog extends StatelessWidget {
  final VoidCallback onScanTap;

  const _ScanQrDialog({required this.onScanTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 345.w,
        padding: EdgeInsets.symmetric(vertical: 24.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).inviteToTourScanAQrCode,
              style: AppTextStyleSU.bold20(AppColors.primaryText),
            ),
            24.verticalSpace,
            _buildIllustration(),
            24.verticalSpace,
            GestureDetector(
              onTap: onScanTap,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                child: Text(
                  AppLocalizations.of(context).inviteToTourScan,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      height: 300.h,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // QR code card
            Positioned(
              left: 68.w,
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.dividerColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.fieldBorderColor),
                ),
                child: SvgPicture.string(_qrCodeSvg, height: 80.h, width: 80.w),
              ),
            ),
            // Phone mockup
            Positioned(
              right: 68.w,
              child: Container(
                width: 120.w,
                height: 240.h,
                decoration: BoxDecoration(
                  color: AppColors.selectedBGColor,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 14,
                      offset: const Offset(6, 13),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    8.verticalSpace,
                    Container(
                      width: 40.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                        color: AppColors.buttonDisabledColor,
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SvgPicture.string(
                          _qrCodeSvg,
                          height: 60.h,
                          width: 60.w,
                        ),
                      ),
                    ),
                    Container(
                      width: 39.w,
                      height: 2.h,
                      decoration: BoxDecoration(
                        color: AppColors.buttonDisabledColor,
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _qrCodeSvg =
      '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.01553 2.96376H19.8304V19.4879H3.01553V2.96376ZM0 0.769165V21.6825C0 22.1072 0.350079 22.4512 0.78185 22.4512H22.064C22.4959 22.4512 22.8459 22.1072 22.8459 21.6825V0.769165C22.8459 0.344452 22.4959 0.000499725 22.064 0.000499725H0.78185C0.350079 0.000499725 0 0.344452 0 0.769165Z" fill="#001D3D"/>
<path d="M16.4491 5.93135H6.40799C6.20422 5.93135 6.03906 6.09358 6.03906 6.29341V16.1614C6.03906 16.3612 6.20422 16.5234 6.40799 16.5234H16.4491C16.6529 16.5234 16.818 16.3612 16.818 16.1614V6.29341C16.818 6.09358 16.6529 5.93135 16.4491 5.93135Z" fill="#001D3D"/>
<path d="M3.01553 60.5133H19.8304V77.0367H3.01553V60.5133ZM0 79.232C0 79.656 0.350079 80 0.78185 80H22.064C22.4959 80 22.8459 79.656 22.8459 79.232V58.318C22.8459 57.894 22.4959 57.5493 22.064 57.5493H0.78185C0.350079 57.5493 0 57.894 0 58.318V79.232Z" fill="#001D3D"/>
<path d="M16.4491 63.4782H6.40799C6.20422 63.4782 6.03906 63.6404 6.03906 63.841V73.7083C6.03906 73.9081 6.20422 74.0703 6.40799 74.0703H16.4491C16.6529 74.0703 16.818 73.9081 16.818 73.7083V63.841C16.818 63.6404 16.6529 63.4782 16.4491 63.4782Z" fill="#001D3D"/>
<path d="M60.1678 2.96376H76.9823V19.4879H60.1678V2.96376ZM57.9338 22.4512H79.2163C79.6478 22.4512 79.9978 22.1072 79.9978 21.6825V0.769165C79.9978 0.344452 79.6478 0.000499725 79.2163 0.000499725H57.9338C57.5024 0.000499725 57.1523 0.344452 57.1523 0.769165V21.6825C57.1523 22.1072 57.5024 22.4512 57.9338 22.4512Z" fill="#001D3D"/>
<path d="M73.5978 5.93135H63.5566C63.3526 5.93135 63.1875 6.09358 63.1875 6.29341V16.1614C63.1875 16.3612 63.3526 16.5234 63.5566 16.5234H73.5978C73.8018 16.5234 73.9669 16.3612 73.9669 16.1614V6.29341C73.9669 6.09358 73.8018 5.93135 73.5978 5.93135Z" fill="#001D3D"/>
<path d="M30.2533 13.75V8.2503H33.0033V5.5001H35.753V2.7506H33.0033V0.000396729H30.2533H27.5036V2.7506H30.2533V5.5001H27.5036H24.7539V8.2503V10.9998V13.75H27.5036H30.2533Z" fill="#001D3D"/>
<path d="M30.2533 27.5V21.9996H27.5036V16.5006H24.7539V19.2501V21.9996V24.7498V27.5H27.5036H30.2533Z" fill="#001D3D"/>
<path d="M30.2533 74.4375V71.6246H27.5036V66.1249H30.2533H33.0033V66.0616V63.3121V60.5619H35.753V60.4992V57.749H33.0033V60.4992H30.2533V57.749H27.5036V54.9995H24.7539V57.749V60.4992V60.5619V63.3121V66.0616V66.1249V68.8744V71.6246V71.688V74.4375H27.5036H30.2533Z" fill="#001D3D"/>
<path d="M24.7527 52.2498H35.7518V49.5003H38.5016V46.7501H41.2513V49.5003H44.0018H46.7508V52.2498V55H49.5006V52.2498V49.5003V46.7501H46.7508H44.0018V43.9999V41.2504H46.7508V38.5009V35.7507H44.0018H41.2513V38.5009V41.2504H38.5016V43.9999H35.7518H33.0021H30.2521H27.5024H24.7527V46.7501H22.0025H19.2528H16.5032H13.7535V43.9999V41.2504H11.0033V38.5009V35.7507H8.2536H5.50391V38.5009V41.2504V43.9999H8.2536H11.0033V46.7501V49.5003H13.7535V52.2498H16.5032V49.5003H19.2528H22.0025H24.7527V52.2498Z" fill="#001D3D"/>
<path d="M21.9997 24.7498H19.25V27.5H21.9997V24.7498Z" fill="#001D3D"/>
<path d="M21.9997 33V30.2505H19.25V33H21.9997Z" fill="#001D3D"/>
<path d="M19.25 35.7483V38.4985H24.7499V41.248H27.4996V38.4985H30.2492H32.9992V35.7483H35.749V38.4985H38.4987V35.7483V32.9981V30.2486H41.2485V27.4991V24.7489H43.999V21.9987V19.2493H41.2485V21.9987H38.4987V24.7489H35.749V27.4991V30.2486H32.9992H30.2492V32.9981H27.4996V35.7483H24.7499H21.9997H19.25Z" fill="#001D3D"/>
<path d="M19.25 52.2498V55H21.9997V52.2498H19.25Z" fill="#001D3D"/>
<path d="M16.5 41.2485V43.998H21.9994V41.2485H19.2497V38.499H16.5V41.2485Z" fill="#001D3D"/>
<path d="M16.5002 32.9977H13.75V38.498H16.5002V35.7478V32.9977Z" fill="#001D3D"/>
<path d="M13.7533 30.25H19.2531V27.5005H16.5035V24.7503H13.7533H11.0036H8.25391V27.5005V30.25H11.0036H13.7533Z" fill="#001D3D"/>
<path d="M8.25391 52.248H11.0036V49.4985H8.25391V52.248Z" fill="#001D3D"/>
<path d="M8.2536 33V30.2505H5.50391V33H8.2536Z" fill="#001D3D"/>
<path d="M5.50391 46.7478V49.498H8.2536V46.7478H5.50391Z" fill="#001D3D"/>
<path d="M2.74969 27.4988H0V35.748H2.74969V32.9978V30.2484H5.49987V27.4988H2.74969Z" fill="#001D3D"/>
<path d="M0 43.9982V52.248H2.74969V41.2486H0V43.9982Z" fill="#001D3D"/>
<path d="M57.7461 57.7477V60.5605H60.4958V60.4979H60.5589V57.7477H60.4958H57.7461Z" fill="#001D3D"/>
<path d="M66.1246 66.061V66.1244H66.0623V68.8739H63.3118V66.1244H66.0623V66.061H66.1246ZM60.5621 63.3115H54.9995V54.999H63.3118V57.7485V60.4987V60.5613V63.3115H60.5621ZM71.6249 43.9989V46.7491H68.8751V49.4993H66.1246V46.7491V43.9989H66.0623H63.3118H60.5621H60.499H57.7493V46.7491V49.4993H54.9995H52.2497V52.2488V54.999V57.7485V60.4987V60.5613V63.3115V66.061H49.4993H46.7495V66.1244V68.8739V71.6241H44.0005V71.6874V74.4369H41.25V77.1871V77.2498V80H44.0005H46.7495V77.2498V77.1871V74.4369H49.4993V71.6874V71.6241V68.8739H52.2497H54.9995V66.1244H57.7493H60.499V66.061H60.5621V66.1244H60.499V68.8739H57.7493V71.6241H54.9995V71.6874V74.4369H52.2497V77.1871V77.2498V80H54.9995H57.7493V77.2498H60.499V77.1871H60.5621V77.2498H63.3118V80H66.0623H66.1246V77.2498H66.0623V77.1871H66.1246V74.4369H66.0623H63.3118H60.5621V71.6874H60.499V71.6241H60.5621V71.6874H63.3118H66.0623V71.6241H66.1246V71.6874H68.8751V71.6241V68.8739H71.6249H71.6879V66.1244H71.6249V66.061H71.6879V63.3115H71.6249H68.8751H66.1246V60.5613H66.0623V60.4987H66.1246V57.7485V54.999V52.2488H68.8751V54.999H71.6249H71.6879V52.2488V49.4993H74.4377V52.2488V54.999H77.1874V57.7485H74.4377H71.6879H71.6249H68.8751V60.4987V60.5613H71.6249V60.4987H71.6879V60.5613H74.4377V63.3115V66.061V66.1244H77.1874V66.061H77.2505V66.1244H77.1874V68.8739H74.4377V71.6241V71.6874H77.1874V71.6241H77.2505V71.6874H77.1874V74.4369H74.4377V77.1871H71.6879V77.2498H71.6249V80H71.6879H74.4377V77.2498H77.1874V77.1871H77.2505V77.2498H80.0003V77.1871V74.4369V71.6874V71.6241V68.8739V66.1244V66.061V63.3115H77.2505V60.5613H77.1874V60.4987H77.2505V57.7485H80.0003V54.999H77.2505V52.2488H80.0003V49.4993V46.7491V43.9989H77.2505V41.2494H77.1874H74.4377V43.9989H77.1874V46.7491H74.4377V43.9989H71.6879V41.2494H71.6249H68.8751V43.9989H71.6249Z" fill="#001D3D"/>
<path d="M71.6921 32.9986H68.8793V35.7488H66.0665V38.499H63.316V35.7488H60.5662H60.5032H57.7534H55.0037H52.2539V38.499V41.2485V43.998H55.0037V41.2485H57.7534H60.5032H60.5662H63.316H66.0665H66.1288H68.8793V38.499H71.629H71.6921V35.7488H74.4418V32.9986H71.6921Z" fill="#001D3D"/>
<path d="M77.188 38.5H80.0008V30.2501H77.251V27.5006H77.188H74.4382V24.7504H71.6884H71.6254H68.8756H66.1251H66.0628H63.3123H60.5626H60.4995H57.7498V27.5006H55V30.2501V32.9996H57.7498V30.2501H60.4995H60.5626V27.5006H63.3123H66.0628V30.2501H66.1251H68.8756H71.6254H71.6884H74.4382H77.188V32.9996V35.7498H74.4382V38.5H77.188Z" fill="#001D3D"/>
<path d="M54.9963 8.25V5.4998H49.4961V8.25H52.2466H54.9963Z" fill="#001D3D"/>
<path d="M55.0037 22V19.2505H52.2539V22H55.0037Z" fill="#001D3D"/>
<path d="M49.4961 24.7498V27.5H52.2466V21.9996H49.4961V24.7498Z" fill="#001D3D"/>
<path d="M49.4998 43.998V41.2485H46.75V43.998H49.4998Z" fill="#001D3D"/>
<path d="M43.9961 19.2505H46.7451V22H49.4949V19.2505H52.2454V16.501H54.9951V13.7508V11.0006H52.2454H49.4949V13.7508H46.7451H43.9961V16.501V19.2505Z" fill="#001D3D"/>
<path d="M43.9961 30.2485V32.998H49.4949V30.2485H46.7451V27.499V24.7488H43.9961V27.499V30.2485Z" fill="#001D3D"/>
<path d="M41.2456 60.5619V63.3121H35.7461V66.125H38.4958H41.2456H43.9961V66.0616V63.3121H46.7451V60.5619V60.4993V57.7491H43.9961V54.9996H41.2456V52.2494H38.4958V54.9996V57.7491H41.2456V60.4993V60.5619Z" fill="#001D3D"/>
<path d="M41.2537 2.7503H44.0041V8.25H46.7532V5.4998V2.7503V0.000100136H44.0041H41.2537H38.5039V2.7503V5.4998H41.2537V2.7503Z" fill="#001D3D"/>
<path d="M41.2456 13.7498H43.9961V10.9996H41.2456V8.2501H38.4958V10.9996H35.7461V13.7498H38.4958V16.5H41.2456V13.7498Z" fill="#001D3D"/>
<path d="M41.2493 71.6246V68.8744H33V71.688H35.7498H38.4995V74.4375H41.2493V71.688V71.6246Z" fill="#001D3D"/>
<path d="M38.4958 16.501H35.7461V22H38.4958V19.2505V16.501Z" fill="#001D3D"/>
<path d="M35.7458 80V74.4369H32.9961V77.1871H30.2461V77.2498V80H32.9961H35.7458Z" fill="#001D3D"/>
<path d="M32.9961 16.5V13.7498H30.2461V16.5H32.9961Z" fill="#001D3D"/>
<path d="M32.9961 19.2505H30.2461V22H32.9961V19.2505Z" fill="#001D3D"/>
</svg>
''';
}
