import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class InsuranceInformationScreen extends StatelessWidget {
  const InsuranceInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        leading: const SizedBox.shrink(),
        title: "Insurance Information",
        actions: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: SvgPicture.string(
                '''<svg width="28" height="28" viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 7L7 21M7 7L21 21" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                height: 28.h,
                width: 28.w,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _headerSection(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  24.verticalSpace,
                  _coverageSection(
                    icon: _shieldIcon,
                    title: "Personal Belongings",
                    coverage: "Up to \$15,000",
                    whatItIs:
                        "In case of a fire, water damage, or theft, you'll be covered for the cost of repairing or replacing your personal belongings.",
                    example:
                        "If a visitor slips on your icy steps and breaks their leg, your coverage would help cover medical bills and legal fees.",
                  ),
                  24.verticalSpace,
                  _coverageSection(
                    icon: _patientIcon,
                    title: "Bodily Injury Liability",
                    coverage: "Up to \$1,000,000",
                    whatItIs:
                        "If a guest in your home gets injured due to your negligence, your coverage would help pay for their medical bills and other costs.",
                    example:
                        "If your apartment is broken into and your valuables are stolen, your coverage would replace them.",
                  ),
                  24.verticalSpace,
                  _coverageSection(
                    icon: _repairIcon,
                    title: "Property Damage",
                    coverage: "Up to \$100,000",
                    whatItIs:
                        "The cost of repairs and replacements are covered if you accidentally damage your landlord's or neighbour's belongings.",
                  ),
                  24.verticalSpace,
                  _coverageSection(
                    icon: _healthcareIcon,
                    title: "Medical Payments",
                    coverage: "Up to \$10,000",
                    whatItIs:
                        "Medical expenses are paid for by your tenant coverage if a visitor accidentally hurts themselves in your home.",
                  ),
                  24.verticalSpace,
                  _coverageSection(
                    icon: _petPawIcon,
                    title: "Animal Liability",
                    coverage: "Up to \$100,000",
                    whatItIs:
                        "Medical bills and legal fees are covered if your pet injures a visitor in your home or damages someone else's property.",
                  ),
                  24.verticalSpace,
                  _coverageSection(
                    icon: _bedIcon,
                    title: "Additional Living Expenses",
                    coverage: "Up to \$4,000",
                    whatItIs:
                        "If you're unable to live in your rental home because of a fire or flood, you'll get covered for the cost of temporary housing during renovations.",
                    example:
                        "If a fire makes your apartment unlivable, tenant insurance covers hotel and meal costs during repairs.",
                  ),
                  32.verticalSpace,
                  _faqSection(
                    title: "What is Personal Property Coverage?",
                    description:
                        "In case of a fire, water damage, or theft, you'll be covered for the cost of repairing or replacing your personal belongings (like furniture, electronics, and clothing) up to your selected tier limit (\$0 to \$15,000).",
                  ),
                  24.verticalSpace,
                  _faqSection(
                    title: "What is Personal Liability?",
                    description:
                        "SingleKey policies include up to \$1,000,000 in Bodily Injury Liability and \$100,000 in Property Damage. If a guest is injured in your home, or if you accidentally cause damage to your landlord's or neighbour's belongings (like accidentally flooding your apartment), this covers the medical bills, repair costs, and legal fees.",
                  ),
                  24.verticalSpace,
                  _faqSection(
                    title: "How does the Deductible work?",
                    description:
                        "SingleKey applies a flat \$500 deductible for all Personal Property coverage tiers. This is the out-of-pocket amount you pay before insurance covers the rest. There is no deductible for Bodily Injury, Property Damage, or Medical Payment claims.",
                  ),
                  32.verticalSpace,
                  _footerSection(),
                  42.verticalSpace,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFFE8F6FF).withValues(alpha: 0.4),
            const Color(0xFF809DE5).withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Column(
        children: [
          Text(
            "Affordable Tenant\nInsurance for Renters",
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryText,
              textHeight: 32 / 24,
            ),
            textAlign: TextAlign.center,
          ),
          16.verticalSpace,
          Text(
            "Get covered in just 3 clicks—no quotes or credit checks. Protect yourself against accidental damage and unexpected events with comprehensive tenant insurance.",
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 22 / 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _coverageSection({
    required String icon,
    required String title,
    required String coverage,
    required String whatItIs,
    String? example,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 36.h,
              width: 36.w,
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                borderRadius: BorderRadius.circular(14.r),
              ),
              alignment: Alignment.center,
              child: SvgPicture.string(icon, height: 20.h, width: 20.w),
            ),
            12.horizontalSpace,
            Text(
              title,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryText,
                textHeight: 24 / 20,
              ),
            ),
          ],
        ),
        12.verticalSpace,
        Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: _bulletItem(
            text: "Coverage: $coverage",
            style: AppTextStyleSU.regular18(
              AppColors.primaryText,
              textHeight: 24 / 18,
            ),
          ),
        ),
        12.verticalSpace,
        Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: _bulletItem(
            text: "What it is:",
            style: AppTextStyleSU.regular18(
              AppColors.primaryText,
              textHeight: 24 / 18,
            ),
          ),
        ),
        4.verticalSpace,
        Padding(
          padding: EdgeInsets.only(left: 33.w),
          child: Text(
            whatItIs,
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
          ),
        ),
        if (example != null) ...[
          12.verticalSpace,
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: _bulletItem(
              text: "Example:",
              style: AppTextStyleSU.regular18(
                AppColors.primaryText,
                textHeight: 24 / 18,
              ),
            ),
          ),
          4.verticalSpace,
          Padding(
            padding: EdgeInsets.only(left: 33.w),
            child: Text(
              example,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 20 / 16,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _bulletItem({required String text, required TextStyle style}) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Container(
              height: 5.h,
              width: 5.w,
              decoration: const BoxDecoration(
                color: AppColors.primaryText,
                shape: BoxShape.circle,
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }

  Widget _faqSection({required String title, required String description}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryText,
              textHeight: 24 / 18,
            ),
          ),
          8.verticalSpace,
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              description,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 20 / 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.blueSegment.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text(
            "Powered by",
            style: AppTextStyleSU.regular10(AppColors.subTextColor),
          ),
          Image.asset(
            "assets/images/singlekey_logo.png",
            height: 50.h,
            width: 116.w,
          ),
          16.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "In partnership with",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
              8.horizontalSpace,
              SvgPicture.string(
                '''<svg width="86" height="20" viewBox="0 0 86 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30613_110272)">
<path d="M41.3934 7.07031L38.255 16.6149H36.1134L34.3319 10.8365L32.5596 16.6149H30.4734L27.3811 7.07031H29.7626L31.5903 12.9872H31.6642L33.418 7.07031H35.338L37.1103 12.9872H37.1842L38.9565 7.07031H41.3934Z" fill="#F93B55"/>
<path d="M44.7267 16.7996C43.8097 16.7996 43.0436 16.5473 42.4282 16.0427C41.8128 15.538 41.5051 14.818 41.5051 13.8827C41.5051 12.8365 41.8928 12.0427 42.6682 11.5011C43.4497 10.9534 44.6867 10.6704 46.379 10.6519L47.5697 10.6334V10.0611C47.5697 9.6242 47.4405 9.28882 47.182 9.05497C46.9297 8.81497 46.5359 8.69805 46.0005 8.7042C45.6067 8.71036 45.2313 8.80266 44.8744 8.98113C44.5236 9.15959 44.2836 9.47036 44.1544 9.91343H41.9113C41.9605 8.87959 42.3759 8.11651 43.1574 7.6242C43.939 7.1319 44.9267 6.88574 46.1205 6.88574C47.5851 6.88574 48.6221 7.15651 49.2313 7.69805C49.8467 8.23343 50.1544 8.96882 50.1544 9.9042V16.615H47.902L47.6805 14.9719C47.3544 15.6611 46.9451 16.138 46.4528 16.4027C45.9667 16.6673 45.3913 16.7996 44.7267 16.7996ZM45.6313 15.0273C45.9574 15.0273 46.2682 14.9534 46.5636 14.8057C46.859 14.6519 47.099 14.455 47.2836 14.215C47.4744 13.9688 47.5697 13.7073 47.5697 13.4304V12.018L46.6005 12.0365C46.1513 12.0427 45.7328 12.095 45.3451 12.1934C44.9574 12.2919 44.6436 12.458 44.4036 12.6919C44.1697 12.9196 44.0528 13.2273 44.0528 13.615C44.0528 14.058 44.2036 14.4057 44.5051 14.658C44.8128 14.9042 45.1882 15.0273 45.6313 15.0273Z" fill="#F93B55"/>
<path d="M55.1257 16.7815C54.4181 16.7815 53.8581 16.6984 53.4457 16.5323C53.0396 16.3661 52.7381 16.1477 52.5411 15.8769C52.3442 15.6 52.2181 15.2954 52.1627 14.9631C52.1073 14.6246 52.0796 14.2831 52.0796 13.9384V2.89844H54.7196V13.6061C54.7196 13.9569 54.7965 14.2431 54.9504 14.4646C55.1042 14.6861 55.3873 14.8184 55.7996 14.8615L56.2519 14.8892V16.5508C56.0673 16.6184 55.8765 16.6738 55.6796 16.7169C55.4888 16.76 55.3042 16.7815 55.1257 16.7815Z" fill="#F93B55"/>
<path d="M57.5486 16.616V7.07136H60.1978V8.41905C60.4194 8.07443 60.7486 7.75136 61.1855 7.44982C61.6224 7.14213 62.2163 6.98828 62.967 6.98828C63.5517 6.98828 64.0963 7.10213 64.6009 7.32982C65.1117 7.55751 65.524 7.91751 65.8378 8.40982C66.1517 8.89597 66.3086 9.5329 66.3086 10.3206V16.616H63.6132V10.6529C63.6132 10.136 63.4563 9.74828 63.1424 9.48982C62.8347 9.23136 62.4624 9.10213 62.0255 9.10213C61.5824 9.10213 61.1732 9.21905 60.7978 9.4529C60.4286 9.68674 60.244 10.0375 60.244 10.5052V16.616H57.5486Z" fill="#F93B55"/>
<path d="M71.4218 16.7995C70.8372 16.7995 70.2649 16.6795 69.7049 16.4395C69.1511 16.1995 68.6926 15.8488 68.3295 15.3872C67.9665 14.9195 67.7849 14.3472 67.7849 13.6703V7.07031H70.4803V13.3288C70.4803 13.7719 70.6249 14.1349 70.9141 14.418C71.2034 14.7011 71.628 14.8426 72.188 14.8426C72.7111 14.8426 73.1295 14.7072 73.4434 14.4365C73.7572 14.1595 73.9141 13.7749 73.9141 13.2826V7.07031H76.5818V16.6149H74.5511L74.2372 14.7226C74.1265 15.2826 73.9172 15.7134 73.6095 16.0149C73.308 16.3103 72.9603 16.5134 72.5665 16.6242C72.1788 16.7411 71.7972 16.7995 71.4218 16.7995Z" fill="#F93B55"/>
<path d="M84.1303 8.9433H82.0072L82.0256 14.0295C82.0256 14.3802 82.0933 14.6018 82.2287 14.6941C82.3641 14.7802 82.5795 14.8233 82.8749 14.8233H84.158V16.4848C84.0287 16.5402 83.8349 16.5925 83.5764 16.6418C83.3179 16.691 82.9549 16.7156 82.4872 16.7156C81.6503 16.7156 81.001 16.6079 80.5395 16.3925C80.0841 16.1771 79.7672 15.8756 79.5887 15.4879C79.4103 15.1002 79.321 14.651 79.321 14.1402V8.9433H77.7703V7.06945H79.4133L80.0872 4.18945H82.0072V7.06022H84.1303V8.9433Z" fill="#F93B55"/>
<path d="M16.0583 5.97702C17.985 5.87622 19.5147 6.95902 20.3429 7.62952C21.4154 8.49878 18.9755 10.4209 18.2874 10.6532C17.6782 10.8589 16.989 11.2457 16.6714 11.6138C17.6701 11.7992 21.5278 12.6447 20.8492 14.2554C20.6862 14.6323 20.3171 14.8339 19.9266 14.7637C14.447 13.7558 10.7695 14.1984 3.47034 19.479C2.55879 20.156 1.91135 19.0727 2.05 18.2476C2.19311 17.396 2.97471 15.1888 4.95628 13.173C3.26388 13.341 1.16192 13.0156 0.337863 11.3325C-0.414051 9.78598 0.190558 8.17155 1.14887 6.90644C2.01765 5.75635 3.17588 2.54165 1.53822 1.43813C1.18608 1.20085 0.139422 0.78379 0.179331 0.422783C0.214279 0.106647 0.699226 0.0108987 1.53822 -0.000586079C2.39329 -0.0122901 3.66557 0.238115 4.9496 0.885217C8.14375 2.49497 6.49902 5.86355 4.95628 8.11905C3.95314 9.5857 2.90393 12.3232 5.88194 11.8456C8.23868 11.4675 12.9721 10.2131 13.8676 7.52032C13.6314 7.22573 12.5698 6.20339 13.2305 5.84558C14.2904 5.27149 15.4147 5.65275 16.0583 5.97702Z" fill="#F93B55"/>
</g>
<defs>
<clipPath id="clip0_30613_110272">
<rect width="85.2308" height="20" fill="white"/>
</clipPath>
</defs>
</svg>''',
                height: 20.h,
              ),
              8.horizontalSpace,
              Text(
                "Insurance",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Text(
            "We believe that getting tenant insurance shouldn't be a hurdle in the renting process. That's why we've integrated SingleKey, Canada's leading rental platform, which has partnered with Walnut, a leader in embedded insurance.\n\nTogether, they provide a seamless, reliable, and entirely digital Tenant Coverage experience directly within our platform.",
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
          ),
          16.verticalSpace,
          Text(
            "Terms & Conditions apply",
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
              textHeight: 20 / 14,
            ),
          ),
        ],
      ),
    );
  }
}

// --- SVG Icon strings ---

const String _shieldIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.8307 7.5026V5.0026C15.8307 4.56058 15.6551 4.13665 15.3426 3.82409C15.03 3.51153 14.6061 3.33594 14.1641 3.33594H5.83073C5.3887 3.33594 4.96478 3.51153 4.65222 3.82409C4.33966 4.13665 4.16406 4.56058 4.16406 5.0026V7.5026" stroke="#176FEB" stroke-width="1.4991" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.5 13.3333C2.5 13.7754 2.67559 14.1993 2.98816 14.5118C3.30072 14.8244 3.72464 15 4.16667 15H15.8333C16.2754 15 16.6993 14.8244 17.0118 14.5118C17.3244 14.1993 17.5 13.7754 17.5 13.3333V9.16667C17.5 8.72464 17.3244 8.30072 17.0118 7.98816C16.6993 7.6756 16.2754 7.5 15.8333 7.5C15.3913 7.5 14.9674 7.6756 14.6548 7.98816C14.3423 8.30072 14.1667 8.72464 14.1667 9.16667V10.4167C14.1667 10.5272 14.1228 10.6332 14.0446 10.7113C13.9665 10.7894 13.8605 10.8333 13.75 10.8333H6.25C6.13949 10.8333 6.03351 10.7894 5.95537 10.7113C5.87723 10.6332 5.83333 10.5272 5.83333 10.4167V9.16667C5.83333 8.72464 5.65774 8.30072 5.34518 7.98816C5.03262 7.6756 4.60869 7.5 4.16667 7.5C3.72464 7.5 3.30072 7.6756 2.98816 7.98816C2.67559 8.30072 2.5 8.72464 2.5 9.16667V13.3333Z" stroke="#176FEB" stroke-width="1.4991" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M4.16406 15V16.6667" stroke="#176FEB" stroke-width="1.4991" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.8359 15V16.6667" stroke="#176FEB" stroke-width="1.4991" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

const String _patientIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.6668 18.3334V15.8334C16.6668 13.4767 16.6668 12.2975 15.9343 11.5659C15.2027 10.8325 14.0235 10.8325 11.6668 10.8325H8.3335C5.97683 10.8325 4.79766 10.8325 4.066 11.5659C3.3335 12.2975 3.3335 13.4767 3.3335 15.8325C3.3335 16.61 3.3335 16.9984 3.46016 17.3042C3.54392 17.5065 3.66674 17.6904 3.8216 17.8452C3.97646 18.0001 4.16031 18.1229 4.36266 18.2067C4.6685 18.3334 5.05683 18.3334 5.8335 18.3334V11.25M7.91683 10.8334L10.4168 18.3334" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10.0002 15.8332H12.0835C12.415 15.8332 12.733 15.9649 12.9674 16.1993C13.2018 16.4337 13.3335 16.7516 13.3335 17.0832C13.3335 17.4147 13.2018 17.7326 12.9674 17.9671C12.733 18.2015 12.415 18.3332 12.0835 18.3332H10.4168M12.9168 5.4165V4.58317C12.9168 4.20015 12.8414 3.82088 12.6948 3.46701C12.5482 3.11314 12.3334 2.79161 12.0626 2.52078C11.7917 2.24994 11.4702 2.0351 11.1163 1.88852C10.7625 1.74195 10.3832 1.6665 10.0002 1.6665C9.61714 1.6665 9.23787 1.74195 8.884 1.88852C8.53014 2.0351 8.20861 2.24994 7.93777 2.52078C7.66693 2.79161 7.45209 3.11314 7.30551 3.46701C7.15894 3.82088 7.0835 4.20015 7.0835 4.58317V5.4165C7.0835 5.79953 7.15894 6.1788 7.30551 6.53266C7.45209 6.88653 7.66693 7.20806 7.93777 7.4789C8.20861 7.74974 8.53014 7.96458 8.884 8.11115C9.23787 8.25773 9.61714 8.33317 10.0002 8.33317C10.3832 8.33317 10.7625 8.25773 11.1163 8.11115C11.4702 7.96458 11.7917 7.74974 12.0626 7.4789C12.3334 7.20806 12.5482 6.88653 12.6948 6.53266C12.8414 6.1788 12.9168 5.79953 12.9168 5.4165Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

const String _repairIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.16667 9.16667L5 5" stroke="#176FEB" stroke-width="1.25"/>
<path d="M4.16666 6.24985L6.24999 4.16651L3.74999 2.91651L2.91666 3.74985L4.16666 6.24985ZM16.6458 7.47901C17.0459 7.07928 17.3212 6.57184 17.438 6.01849C17.5549 5.46514 17.5084 4.88974 17.3042 4.36235L16.1192 5.54735H14.4525V3.88068L15.6375 2.69568C15.1101 2.49096 14.5345 2.44406 13.9809 2.56069C13.4273 2.67732 12.9195 2.95245 12.5195 3.35255C12.1195 3.75265 11.8445 4.26045 11.728 4.81409C11.6115 5.36772 11.6585 5.9433 11.8633 6.47068L6.47166 11.8632C5.94427 11.6583 5.3687 11.6113 4.81506 11.7278C4.26143 11.8443 3.75362 12.1193 3.35352 12.5194C2.95342 12.9194 2.6783 13.4271 2.56167 13.9807C2.44504 14.5343 2.49194 15.1099 2.69666 15.6373L3.88082 14.4523H5.54749V16.119L4.36249 17.304C4.88979 17.5087 5.46523 17.5557 6.01874 17.4392C6.57226 17.3227 7.07996 17.0478 7.48001 16.6479C7.88007 16.248 8.15522 15.7405 8.27195 15.187C8.38869 14.6335 8.34197 14.0581 8.13749 13.5307L13.5308 8.13735C14.058 8.34125 14.6331 8.38758 15.1861 8.2707C15.7391 8.15383 16.2462 7.87878 16.6458 7.47901Z" stroke="#176FEB" stroke-width="1.25" stroke-linejoin="round"/>
<path d="M9.83105 12.0831L14.5011 16.7531C14.6055 16.8578 14.7297 16.9408 14.8663 16.9975C15.0029 17.0542 15.1494 17.0833 15.2973 17.0833C15.4452 17.0833 15.5917 17.0542 15.7283 16.9975C15.8649 16.9408 15.9891 16.8578 16.0936 16.7531L16.7536 16.0931C16.8582 15.9886 16.9413 15.8645 16.998 15.7278C17.0546 15.5912 17.0838 15.4447 17.0838 15.2968C17.0838 15.1489 17.0546 15.0024 16.998 14.8658C16.9413 14.7292 16.8582 14.6051 16.7536 14.5006L12.0836 9.83057" stroke="#176FEB" stroke-width="1.25" stroke-linejoin="round"/>
</svg>''';

const String _healthcareIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.99671 2.12644C8.22505 1.36477 9.29838 1.67144 9.94255 2.16061C10.2067 2.36061 10.3392 2.46061 10.4167 2.46061C10.4942 2.46061 10.6267 2.36061 10.8909 2.16061C11.535 1.67144 12.6075 1.36477 13.8367 2.12644C15.45 3.12644 15.815 6.42311 12.095 9.20477C11.3859 9.73477 11.0317 9.99977 10.4167 9.99977C9.80171 9.99977 9.44755 9.73477 8.73921 9.20477C5.01838 6.42311 5.38338 3.12561 6.99671 2.12644Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round"/>
<path d="M3.3335 11.6665H5.32933C5.57433 11.6665 5.816 11.7215 6.03516 11.8282L7.73683 12.6515C7.956 12.7573 8.19766 12.8123 8.4435 12.8123H9.31183C10.1518 12.8123 10.8335 13.4715 10.8335 14.2848C10.8335 14.3182 10.811 14.3465 10.7785 14.3557L8.661 14.9415C8.28104 15.0465 7.87588 15.0097 7.521 14.8382L5.70183 13.9582" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10.8335 13.7496L14.661 12.5737C14.9942 12.4715 15.3512 12.4771 15.681 12.5898C16.0109 12.7025 16.2967 12.9165 16.4977 13.2012C16.8052 13.6262 16.6802 14.2362 16.2318 14.4946L9.96933 18.1087C9.77351 18.222 9.55667 18.2943 9.33203 18.3211C9.10738 18.3479 8.87964 18.3287 8.66266 18.2646L3.3335 16.6829" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

const String _petPawIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30613_111033)">
<path d="M12.9536 6.3989C13.8251 6.3989 14.5294 5.47318 14.5294 4.33033C14.5294 3.18747 13.8236 2.26318 12.9536 2.26318C12.0851 2.26318 11.3794 3.1889 11.3794 4.33033C11.3794 5.47318 12.0851 6.3989 12.9536 6.3989ZM7.04793 6.3989C7.9165 6.3989 8.62222 5.47318 8.62222 4.33033C8.62222 3.18747 7.91507 2.26318 7.04793 2.26318C6.18079 2.26318 5.47222 3.1889 5.47222 4.33033C5.47222 5.47318 6.17793 6.3989 7.04793 6.3989ZM17.2194 11.6489C18.1336 11.6489 18.8736 10.7232 18.8736 9.58033C18.8736 8.43747 18.1322 7.51318 17.2194 7.51318C16.3065 7.51318 15.5636 8.4389 15.5636 9.58033C15.5636 10.7232 16.3065 11.6489 17.2194 11.6489ZM2.78222 11.6489C3.6965 11.6489 4.4365 10.7232 4.4365 9.58033C4.4365 8.43747 3.69507 7.51461 2.78222 7.51461C1.86793 7.51461 1.12793 8.44033 1.12793 9.58175C1.12793 10.7246 1.86793 11.6489 2.78222 11.6489ZM14.1365 14.9803C14.1365 16.8832 11.9036 17.7375 10.0008 17.7375C8.09793 17.7375 5.86507 16.8832 5.86507 14.9803C5.86507 13.0775 7.24364 10.156 10.0008 10.156C12.7579 10.156 14.1365 13.0775 14.1365 14.9803Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30613_111033">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>''';

const String _bedIcon =
    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18.3332 14.5833H1.6665M18.3332 17.5V13.3333C18.3332 11.7617 18.3332 10.9767 17.8448 10.4883C17.3565 10 16.5715 10 14.9998 10H4.99984C3.42817 10 2.64317 10 2.15484 10.4883C1.6665 10.9767 1.6665 11.7617 1.6665 13.3333V17.5" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.16667 10V8.51083C9.16667 8.19417 9.11917 8.0875 8.875 7.9625C8.36667 7.7025 7.74917 7.5 7.08333 7.5C6.4175 7.5 5.8 7.7025 5.29167 7.9625C5.0475 8.0875 5 8.19417 5 8.51083V10M15 10V8.51083C15 8.19417 14.9525 8.0875 14.7083 7.9625C14.2 7.7025 13.5825 7.5 12.9167 7.5C12.2508 7.5 11.6333 7.7025 11.125 7.9625C10.8808 8.0875 10.8333 8.19417 10.8333 8.51083V10" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round"/>
<path d="M17.5 10V6.13333C17.5 5.5575 17.5 5.26917 17.34 4.9975C17.18 4.72583 16.9517 4.58417 16.495 4.3025C14.6558 3.16667 12.4167 2.5 10 2.5C7.58333 2.5 5.34417 3.16667 3.505 4.3025C3.04833 4.58417 2.82 4.725 2.66 4.9975C2.5 5.27 2.5 5.5575 2.5 6.13333V10" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round"/>
</svg>''';
