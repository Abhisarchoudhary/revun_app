import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum LockboxOrderStage { placed, preparing, outForDelivery, delivered }

class OrderLockboxDetailView extends StatelessWidget {
  const OrderLockboxDetailView({
    super.key,
    this.stage = LockboxOrderStage.preparing,
  });

  final LockboxOrderStage stage;

  static const Color _primary = Color(0xFF001D3D);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _blue = Color(0xFF176FEB);
  static const Color _heroBg = Color(0xFFE8F0FE);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _iconBg = Color(0xFFF6F7F8);
  static const Color _muted = Color(0xFF99A1AF);
  static const Color _red = Color(0xFFEB1C26);

  static const String _orderPlacedIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.5 7.5V13.5C2.5 17.271 2.5 19.157 3.672 20.328C4.844 21.499 6.729 21.5 10.5 21.5H14M2.5 7.5L3.87 5.315C4.731 3.939 5.162 3.251 5.84 2.875C6.518 2.5 7.33 2.5 8.953 2.5H15.103C16.762 2.5 17.592 2.5 18.279 2.889C18.968 3.279 19.394 3.99 20.248 5.413L21.5 7.5M2.5 7.5H21.5M21.5 11V7.5M12 7.5V2.5M10 10.5H14M18 13C16.067 13 14.5 14.538 14.5 16.434C14.5 17.519 14.938 18.362 15.813 19.115C16.429 19.646 17.551 20.785 18 21.5C18.471 20.8 19.57 19.646 20.188 19.115C21.063 18.362 21.5 17.519 21.5 16.435C21.5 14.537 19.933 13 18 13Z" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18 16.5H18.009" stroke="STROKE" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _preparingIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 9.878V6H18V9.878C18 12.764 18 14.207 17.089 15.103C16.178 16 14.711 16 11.778 16H10.222C7.289 16 5.822 16 4.912 15.103C4 14.207 4 12.763 4 9.878Z" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M4 6L4.673 4.462C5.195 3.268 5.456 2.672 5.985 2.336C6.515 2 7.193 2 8.55 2H13.45C14.807 2 15.486 2 16.015 2.336C16.544 2.672 16.805 3.268 17.327 4.462L18 6M9.5 9H12.5" stroke="STROKE" stroke-width="1.5" stroke-linecap="round"/>
<path d="M3 16H18C18.7956 16 19.5587 16.3161 20.1213 16.8787C20.6839 17.4413 21 18.2044 21 19C21 19.7956 20.6839 20.5587 20.1213 21.1213C19.5587 21.6839 18.7956 22 18 22H3" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17 19H17.009M11 19H11.009M5 19H5.009" stroke="STROKE" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _truckIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.5 17.5C19.5 18.163 19.2366 18.7989 18.7678 19.2678C18.2989 19.7366 17.663 20 17 20C16.337 20 15.7011 19.7366 15.2322 19.2678C14.7634 18.7989 14.5 18.163 14.5 17.5C14.5 16.837 14.7634 16.2011 15.2322 15.7322C15.7011 15.2634 16.337 15 17 15C17.663 15 18.2989 15.2634 18.7678 15.7322C19.2366 16.2011 19.5 16.837 19.5 17.5ZM9.5 17.5C9.5 18.163 9.23661 18.7989 8.76777 19.2678C8.29893 19.7366 7.66304 20 7 20C6.33696 20 5.70107 19.7366 5.23223 19.2678C4.76339 18.7989 4.5 18.163 4.5 17.5C4.5 16.837 4.76339 16.2011 5.23223 15.7322C5.70107 15.2634 6.33696 15 7 15C7.66304 15 8.29893 15.2634 8.76777 15.7322C9.23661 16.2011 9.5 16.837 9.5 17.5Z" stroke="STROKE" stroke-width="1.5"/>
<path d="M14.5 17.5H9.5M19.5 17.5H20.263C20.483 17.5 20.593 17.5 20.685 17.488C21.016 17.4468 21.3239 17.2964 21.5599 17.0606C21.7959 16.8248 21.9465 16.517 21.988 16.186C22 16.093 22 15.983 22 15.763V13C22 11.2761 21.3152 9.62279 20.0962 8.40381C18.8772 7.18482 17.2239 6.5 15.5 6.5M2 4H12C13.414 4 14.121 4 14.56 4.44C15 4.878 15 5.585 15 7V15.5M2 12.75V15C2 15.935 2 16.402 2.201 16.75C2.33265 16.978 2.52199 17.1674 2.75 17.299C3.098 17.5 3.565 17.5 4.5 17.5M2 7H8M2 10H6" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _packageIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 7V12M3 7V17.161C3 18.544 4.946 19.366 8.837 21.009C10.4 21.67 11.182 22 12 22V11.355M15 19C15 19 15.875 19 16.75 21C16.75 21 19.53 16 22 15" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6 12L8 13M17 4L7 9M8.326 9.691L5.405 8.278C3.802 7.502 3 7.114 3 6.5C3 5.886 3.802 5.498 5.405 4.722L8.325 3.309C10.13 2.436 11.03 2 12 2C12.97 2 13.871 2.436 15.674 3.309L18.595 4.722C20.198 5.498 21 5.886 21 6.5C21 7.114 20.198 7.502 18.595 8.278L15.675 9.691C13.87 10.564 12.97 11 12 11C11.03 11 10.129 10.564 8.326 9.691Z" stroke="STROKE" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _pinIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.83594 15C4.31177 15.3433 3.33594 15.87 3.33594 16.4617C3.33594 17.495 6.32094 18.3333 10.0026 18.3333C13.6843 18.3333 16.6693 17.495 16.6693 16.4617C16.6693 15.87 15.6934 15.3433 14.1693 15" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
<path d="M12.0885 7.49935C12.0885 8.05188 11.869 8.58179 11.4783 8.97249C11.0876 9.36319 10.5577 9.58268 10.0052 9.58268C9.45267 9.58268 8.92277 9.36319 8.53207 8.97249C8.14137 8.58179 7.92188 8.05188 7.92188 7.49935C7.92188 6.94681 8.14137 6.41691 8.53207 6.02621C8.92277 5.63551 9.45267 5.41602 10.0052 5.41602C10.5577 5.41602 11.0876 5.63551 11.4783 6.02621C11.869 6.41691 12.0885 6.94681 12.0885 7.49935Z" stroke="#001D3D" stroke-width="1.25"/>
<path d="M11.0492 14.5777C10.7677 14.8485 10.3923 14.9998 10.0017 14.9998C9.6111 14.9998 9.23568 14.8485 8.9542 14.5777C6.38004 12.0835 2.93087 9.29768 4.61254 5.25268C5.52337 3.06518 7.7067 1.66602 10.0017 1.66602C12.2967 1.66602 14.4809 3.06602 15.3909 5.25268C17.0709 9.29185 13.63 12.0918 11.0492 14.5777Z" stroke="#001D3D" stroke-width="1.25"/>
</svg>''';

  static const String _clockIcon =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="8" cy="8" r="6.5" stroke="#6A7282" stroke-width="1.25"/>
<path d="M8 4.66675V8L10 9.66675" stroke="#6A7282" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _calIcon =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="3" width="12" height="11" rx="1.5" stroke="#6A7282" stroke-width="1.25"/>
<path d="M2 6.66675H14" stroke="#6A7282" stroke-width="1.25"/>
<path d="M5.33337 1.66675V3.33342" stroke="#6A7282" stroke-width="1.25" stroke-linecap="round"/>
<path d="M10.6666 1.66675V3.33342" stroke="#6A7282" stroke-width="1.25" stroke-linecap="round"/>
</svg>''';

  static const String _receiptIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.332 5.0013H6.66536M8.33203 8.33464H6.66536M3.33203 15.5396V6.71297C3.33203 4.33464 3.33203 3.1463 4.06453 2.40714C4.7962 1.66797 5.97536 1.66797 8.33203 1.66797H11.6654C14.022 1.66797 15.2012 1.66797 15.9329 2.40714C16.6654 3.14547 16.6654 4.33464 16.6654 6.71297V15.5396C16.6654 16.7988 16.6654 17.4288 16.2804 17.6771C15.6512 18.0821 14.6787 17.2321 14.1895 16.9238C13.7854 16.6688 13.5837 16.5421 13.3587 16.5346C13.117 16.5263 12.9112 16.6488 12.4745 16.9238L10.882 17.928C10.452 18.1988 10.2379 18.3346 9.9987 18.3346C9.75953 18.3346 9.54536 18.1988 9.11536 17.928L7.5237 16.9238C7.1187 16.6688 6.91703 16.5421 6.69286 16.5346C6.45036 16.5263 6.24453 16.6488 5.80786 16.9238C5.3187 17.2321 4.3462 18.0821 3.7162 17.6771C3.33203 17.4288 3.33203 16.7996 3.33203 15.5396Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.082 8.22917C11.392 8.22917 10.832 8.71917 10.832 9.32333C10.832 9.92667 11.392 10.4167 12.082 10.4167C12.772 10.4167 13.332 10.9067 13.332 11.5108C13.332 12.1142 12.772 12.6042 12.082 12.6042M12.082 8.22917C12.6262 8.22917 13.0895 8.53333 13.2612 8.95833M12.082 8.22917V7.5M12.082 12.6042C11.5379 12.6042 11.0745 12.3 10.9029 11.875M12.082 12.6042V13.3333" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>''';

  static const String _supportIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 10.0026C12.5 9.56058 12.6756 9.13665 12.9882 8.82409C13.3007 8.51153 13.7246 8.33594 14.1667 8.33594C15.0507 8.33594 15.8986 8.68713 16.5237 9.31225C17.1488 9.93737 17.5 10.7852 17.5 11.6693C17.5 12.5533 17.1488 13.4012 16.5237 14.0263C15.8986 14.6514 15.0507 15.0026 14.1667 15.0026C13.7246 15.0026 13.3007 14.827 12.9882 14.5144C12.6756 14.2019 12.5 13.778 12.5 13.3359V10.0026ZM7.5 10.0026C7.5 9.56058 7.3244 9.13665 7.01184 8.82409C6.69928 8.51153 6.27536 8.33594 5.83333 8.33594C4.94928 8.33594 4.10143 8.68713 3.47631 9.31225C2.85119 9.93737 2.5 10.7852 2.5 11.6693C2.5 12.5533 2.85119 13.4012 3.47631 14.0263C4.10143 14.6514 4.94928 15.0026 5.83333 15.0026C6.27536 15.0026 6.69928 14.827 7.01184 14.5144C7.3244 14.2019 7.5 13.778 7.5 13.3359V10.0026Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M2.5 11.668V9.16797C2.5 7.17884 3.29018 5.27119 4.6967 3.86467C6.10322 2.45815 8.01088 1.66797 10 1.66797C11.9891 1.66797 13.8968 2.45815 15.3033 3.86467C16.7098 5.27119 17.5 7.17884 17.5 9.16797V13.2063C17.5 14.8805 17.5 15.7171 17.2067 16.3696C16.8724 17.1124 16.2777 17.707 15.535 18.0413C14.8825 18.3346 14.0458 18.3346 12.3717 18.3346H10" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _cancelIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.4987 7.4987L7.4987 12.4987M12.4987 12.4987L7.4987 7.4987M9.9987 17.9154C13.7304 17.9154 15.597 17.9154 16.7562 16.7562C17.9154 15.597 17.9154 13.7312 17.9154 9.9987C17.9154 6.26703 17.9154 4.40036 16.7562 3.2412C15.597 2.08203 13.7312 2.08203 9.9987 2.08203C6.26703 2.08203 4.40036 2.08203 3.2412 3.2412C2.08203 4.40036 2.08203 6.2662 2.08203 9.9987C2.08203 13.7304 2.08203 15.597 3.2412 16.7562C4.40036 17.9154 6.2662 17.9154 9.9987 17.9154Z" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  int get _stageIndex => LockboxOrderStage.values.indexOf(stage);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).orderLockboxOrderDetail,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: IconButton(
              onPressed: () => _showMenu(context),
              icon: Icon(Icons.more_vert, color: _primary, size: 24.w),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
            _hero(),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _deliveryDetails(),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                "Order Tracking",
                style: AppTextStyleSU.semiBold18(_primary),
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _trackingTimeline(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(25.w, 0.h, 10.w, 0.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.23, 1.00),
          end: Alignment(1.00, 0.04),
          colors: [const Color(0xFFE8F6FF), const Color(0xFF809CE4)],
        ),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w700,
                    fontSize: 22.sp,
                    height: 28 / 22,
                  ),
                  children: [
                    TextSpan(
                      text: "Lockbox Ordered\n",
                      style: TextStyle(color: _primary),
                    ),
                    TextSpan(
                      text: "Successfully",
                      style: TextStyle(color: _blue),
                    ),
                  ],
                ),
              ),
              28.verticalSpace,
              Text(
                "Your lockbox request has been\nplaced and is being prepared.",
                style: AppTextStyleSU.regular16(
                  _subtext,
                ).copyWith(height: 20 / 14),
              ),
              24.verticalSpace,
            ],
          ),
          Positioned(
            top: 12,
            right: 0,
            child: Image.asset(
              "assets/images/lockbox_ordering.png",
              width: 140.w,
              height: 140.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Delivery Details", style: AppTextStyleSU.semiBold18(_primary)),
        26.verticalSpace,
        _kv("Delivery method:", "Property Delivery"),
        18.verticalSpace,
        _kv("Order ID:", "LBX-20451"),
        18.verticalSpace,
        _kv("Ordered on:", "Jan 18, 2026"),
        18.verticalSpace,
        _kv("Estimated arrival:", "Jan 21, 2026"),
        24.verticalSpace,
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            10.horizontalSpace,
            SvgPicture.string(_pinIcon, width: 20.w, height: 20.w),
            18.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Delivery address",
                    style: AppTextStyleSU.regular16(_subtext),
                  ),
                  10.verticalSpace,
                  Text(
                    "123 King St W, Toronto",
                    style: AppTextStyleSU.regular16(_primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kv(String key, String value) {
    return Row(
      children: [
        Expanded(child: Text(key, style: AppTextStyleSU.regular18(_subtext))),
        Text(value, style: AppTextStyleSU.regular16(_primary)),
      ],
    );
  }

  static const double _rowHeight = 68;
  static const double _iconSize = 44;

  Widget _trackingTimeline() {
    final steps = const [
      _TrackStep("Order Placed", _orderPlacedIcon, "9:15 AM", "Jan 18, 2026"),
      _TrackStep(
        "Preparing Shipment",
        _preparingIcon,
        "9:15 AM",
        "Jan 18, 2026",
      ),
      _TrackStep("Out for delivery", _truckIcon, null, null),
      _TrackStep("Delivered", _packageIcon, null, null),
    ];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        children: [
          Positioned(
            left: (_iconSize / 2 - 1).w,
            top: (_rowHeight / 1.5).h,
            bottom: (_rowHeight * 2.5).h,
            child: Container(
              width: 2.w,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF6F7F8),
                    Color(0xFF005CE6),
                    Color(0xFFF6F7F8),
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: List.generate(steps.length, (i) {
              return SizedBox(
                height: _rowHeight.h,
                child: _trackRow(steps[i], _stateFor(i)),
              );
            }),
          ),
        ],
      ),
    );
  }

  _StepState _stateFor(int i) {
    if (i < _stageIndex) return _StepState.done;
    if (i == _stageIndex) return _StepState.active;
    return _StepState.pending;
  }

  Widget _trackRow(_TrackStep step, _StepState state) {
    final isActive = state == _StepState.active;
    final isDone = state == _StepState.done;
    final stroke = isActive ? "#FFFFFF" : (isDone ? "#176FEB" : "#99A1AF");
    final textColor = state == _StepState.pending ? _muted : _primary;
    final iconBg = isActive ? _blue : (isDone ? _heroBg : _iconBg);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: _iconSize.w,
          height: _iconSize.w,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: SvgPicture.string(
            step.icon.replaceAll("STROKE", stroke),
            width: 24.w,
            height: 24.w,
          ),
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            step.label,
            style:
                isActive
                    ? AppTextStyleSU.semiBold16(textColor)
                    : AppTextStyleSU.regular16(textColor),
          ),
        ),
        if (step.time != null && step.date != null)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.string(_clockIcon, width: 16.w, height: 16.w),
                  4.horizontalSpace,
                  Text(step.time!, style: AppTextStyleSU.regular14(_subtext)),
                ],
              ),
              8.verticalSpace,
              Row(
                children: [
                  SvgPicture.string(_calIcon, width: 16.w, height: 16.w),
                  4.horizontalSpace,
                  Text(step.date!, style: AppTextStyleSU.regular14(_subtext)),
                ],
              ),
            ],
          ),
      ],
    );
  }

  void _showMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Menu",
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      transitionDuration: const Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 100, right: 16),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 230,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: const [
                    BoxShadow(blurRadius: 20, color: Colors.black12),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      title: AppLocalizations.of(context).orderLockboxViewReceipt,
                      icon: _receiptIcon,
                      onTap: () => Navigator.pop(context),
                    ),
                    _menuItem(
                      title: AppLocalizations.of(context).orderLockboxContactSupport,
                      icon: _supportIcon,
                      onTap: () => Navigator.pop(context),
                    ),
                    _menuItem(
                      title: AppLocalizations.of(context).orderLockboxCancelOrder,
                      icon: _cancelIcon,
                      color: _red,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuItem({
    required String title,
    required String icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SvgPicture.string(icon, width: 20.w, height: 20.h),
            SizedBox(width: 8.w),
            Text(title, style: AppTextStyleSU.regular16(color ?? _primary)),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, active, pending }

class _TrackStep {
  final String label;
  final String icon;
  final String? time;
  final String? date;

  const _TrackStep(this.label, this.icon, this.time, this.date);
}
