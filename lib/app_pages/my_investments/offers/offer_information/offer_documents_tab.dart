import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OfferDocumentsTab extends StatefulWidget {
  const OfferDocumentsTab({super.key});

  @override
  State<OfferDocumentsTab> createState() => _OfferDocumentsTabState();
}

class _OfferDocumentsTabState extends State<OfferDocumentsTab> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).offerDocumentsRequiredTitle,
                style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
              ),
              16.verticalSpace,
              Text(
                AppLocalizations.of(context).offerDocumentsRequiredDescription,
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                ).copyWith(letterSpacing: 0.52, height: 1.3),
              ),
              23.verticalSpace,
              _documentsView(),
              140.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _documentsView() {
    return Column(
      children: [
        _documentRow(
          icon:
              '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M37.6654 30.4055V19.6002C37.6644 18.8692 37.5182 18.1456 37.2353 17.4716C36.9524 16.7975 36.5384 16.1863 36.0174 15.6735C34.9559 14.6295 33.5262 14.0452 32.0374 14.0469H17.9587C16.4699 14.0452 15.0402 14.6295 13.9787 15.6735C13.4579 16.1864 13.0442 16.7976 12.7615 17.4717C12.4788 18.1458 12.3329 18.8693 12.332 19.6002V30.4055C12.332 31.8789 12.9254 33.2909 13.98 34.3322C15.0415 35.3762 16.4712 35.9606 17.96 35.9589H32.0387C33.532 35.9589 34.9627 35.3722 36.0187 34.3322C36.5397 33.8194 36.9537 33.2083 37.2366 32.5342C37.5195 31.8601 37.6644 31.1366 37.6654 30.4055Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24.509 30.2923C24.509 29.2096 24.077 28.1723 23.3063 27.4056C22.5343 26.6378 21.4898 26.2068 20.401 26.2068C19.3122 26.2068 18.2676 26.6378 17.4956 27.4056C17.1146 27.7836 16.8122 28.2333 16.6057 28.7287C16.3993 29.2242 16.293 29.7556 16.293 30.2923M28.4223 20.8936H33.2143M28.4223 25.0016H30.4756M28.4223 29.1096H33.2143M20.401 25.1883C21.1273 25.1883 21.8239 24.8997 22.3375 24.3861C22.8511 23.8725 23.1396 23.1759 23.1396 22.4496C23.1396 21.7233 22.8511 21.0267 22.3375 20.5131C21.8239 19.9995 21.1273 19.7109 20.401 19.7109C19.6746 19.7109 18.978 19.9995 18.4644 20.5131C17.9508 21.0267 17.6623 21.7233 17.6623 22.4496C17.6623 23.1759 17.9508 23.8725 18.4644 24.3861C18.978 24.8997 19.6746 25.1883 20.401 25.1883Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(context).offerDocumentsGovernmentId,
          actionText: "View",
          actionIcon: Icons.remove_red_eye_outlined,
        ),
        24.verticalSpace,
        _documentRow(
          icon:
              '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.0013 38.3385C32.3651 38.3385 38.3346 32.369 38.3346 25.0052C38.3346 17.6414 32.3651 11.6719 25.0013 11.6719C17.6375 11.6719 11.668 17.6414 11.668 25.0052C11.668 32.369 17.6375 38.3385 25.0013 38.3385Z" stroke="#001D3D" stroke-width="2"/>
<path d="M34 25C34 20.0294 29.9706 16 25 16C20.0294 16 16 20.0294 16 25" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
<path d="M25.4817 29.2267C24.9694 29.0894 24.4227 29.1643 23.9619 29.4347C23.5011 29.7052 23.164 30.1492 23.0247 30.6689C22.8854 31.1887 22.9554 31.7418 23.2192 32.2064C23.483 32.671 23.9191 33.0091 24.4314 33.1464C24.9438 33.2837 25.4905 33.2089 25.9513 32.9384C26.412 32.668 26.7491 32.224 26.8884 31.7042C27.0277 31.1844 26.9577 30.6314 26.6939 30.1668C26.4301 29.7022 25.9941 29.364 25.4817 29.2267ZM25.4817 29.2267C25.4817 29.2267 26.9503 23.7458 27.2784 22.5212" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
</svg>
''',
          title: AppLocalizations.of(context).offerDocumentsCreditReport,
          actionText: "Request",
          actionIcon: Icons.notifications_none_outlined,
        ),
        24.verticalSpace,
        _documentRow(
          icon:
              '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.3005 38.8705C20.4863 38.9561 19.6684 39.001 18.8498 39.0052C17.9765 39.0052 17.7711 38.9419 17.0651 38.8705C16.1518 38.7772 15.4651 38.0305 15.3918 37.1152L14.8938 30.8985C14.3445 30.8732 13.1845 30.8452 12.7551 30.8185C11.6871 30.7512 10.8898 29.8285 11.0125 28.7652C11.2964 26.344 11.8242 23.9577 12.5878 21.6425C12.9285 20.6159 13.8145 19.9052 14.8931 19.8159C15.8058 19.7385 17.1058 19.6719 18.8498 19.6719C20.5938 19.6719 21.8938 19.7385 22.8058 19.8152C23.8831 19.9045 24.7698 20.6152 25.1105 21.6419C25.4756 22.7472 25.7868 23.8697 26.0431 25.0052M28.3338 28.3385C28.4725 27.6445 28.7505 26.8812 28.9938 26.2905C29.2625 25.6372 29.8251 25.1539 30.5271 25.0705C30.9056 25.0271 31.2862 25.0053 31.6671 25.0052C32.1051 25.0052 32.4878 25.0325 32.8071 25.0705C33.5091 25.1539 34.0718 25.6372 34.3405 26.2905C34.5838 26.8812 34.8618 27.6439 35.0005 28.3385" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.1823 15.3333C23.1823 16.4826 22.7257 17.5848 21.9131 18.3975C21.1004 19.2101 19.9982 19.6667 18.849 19.6667C17.6997 19.6667 16.5975 19.2101 15.7848 18.3975C14.9722 17.5848 14.5156 16.4826 14.5156 15.3333C14.5156 14.1841 14.9722 13.0819 15.7848 12.2692C16.5975 11.4565 17.6997 11 18.849 11C19.9982 11 21.1004 11.4565 21.9131 12.2692C22.7257 13.0819 23.1823 14.1841 23.1823 15.3333ZM24.4803 30.4333C24.573 29.4633 25.269 28.7093 26.237 28.5927C27.321 28.4613 29.0503 28.3333 31.667 28.3333C34.2836 28.3333 36.0136 28.4613 37.097 28.5927C38.065 28.7093 38.761 29.4633 38.8536 30.4333C38.9303 31.2447 39.0003 32.3433 39.0003 33.6667C39.0003 34.99 38.9303 36.0887 38.8536 36.9C38.761 37.87 38.065 38.624 37.097 38.7407C36.013 38.872 34.2836 39 31.667 39C29.0503 39 27.3203 38.8713 26.237 38.7407C25.269 38.624 24.573 37.87 24.4803 36.9C24.3811 35.8251 24.3321 34.7461 24.3336 33.6667C24.3336 32.3433 24.4036 31.2447 24.4803 30.4333Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(context).offerDocumentsIncomeVerification,
          actionText: "Request",
          actionIcon: Icons.notifications_none_outlined,
        ),
        24.verticalSpace,
        _documentRow(
          icon:
              '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.668 23.6719C11.668 19.9012 11.668 18.0145 12.84 16.8439C14.0106 15.6719 15.8973 15.6719 19.668 15.6719H26.3346C30.1053 15.6719 31.992 15.6719 33.1626 16.8439C34.3346 18.0145 34.3346 19.9012 34.3346 23.6719C34.3346 27.4425 34.3346 29.3292 33.1626 30.4999C31.992 31.6719 30.1053 31.6719 26.3346 31.6719H19.668C15.8973 31.6719 14.0106 31.6719 12.84 30.4999C11.668 29.3292 11.668 27.4425 11.668 23.6719Z" stroke="#001D3D" stroke-width="2"/>
<path d="M34.3349 19.7734C35.6349 19.9014 36.5095 20.1908 37.1629 20.8441C38.3362 22.0148 38.3362 23.9014 38.3362 27.6721C38.3362 31.4428 38.3362 33.3294 37.1629 34.5001C35.9922 35.6734 34.1055 35.6734 30.3362 35.6734H23.6695C19.8962 35.6734 18.0109 35.6734 16.8402 34.5001C16.1869 33.8468 15.8975 32.9721 15.7695 31.6721" stroke="#001D3D" stroke-width="2"/>
<path d="M26.3346 23.6771C26.3346 24.5611 25.9834 25.409 25.3583 26.0341C24.7332 26.6592 23.8854 27.0104 23.0013 27.0104C22.1172 27.0104 21.2694 26.6592 20.6443 26.0341C20.0192 25.409 19.668 24.5611 19.668 23.6771C19.668 22.793 20.0192 21.9452 20.6443 21.3201C21.2694 20.6949 22.1172 20.3438 23.0013 20.3438C23.8854 20.3438 24.7332 20.6949 25.3583 21.3201C25.9834 21.9452 26.3346 22.793 26.3346 23.6771Z" stroke="#001D3D" stroke-width="2"/>
<path d="M30.3346 26.3333V21M15.668 26.3333V21" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
</svg>
''',
          title: AppLocalizations.of(context).offerDocumentsPayStubs,
          actionText: "Request",
          actionIcon: Icons.notifications_none_outlined,
        ),
        24.verticalSpace,
        _documentRow(
          icon:
              '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.6667 20.9987V31.6654M21.6667 20.9987V31.6654M28.3333 20.9987V31.6654M34.3333 20.9987V31.6654M13 33.7987L13 34.8654C13 35.6121 13 35.9855 13.1453 36.2707C13.2732 36.5216 13.4771 36.7256 13.728 36.8534C14.0132 36.9987 14.3866 36.9987 15.1333 36.9987H34.8667C35.6134 36.9987 35.9868 36.9987 36.272 36.8534C36.5229 36.7256 36.7268 36.5216 36.8547 36.2707C37 35.9855 37 35.6121 37 34.8654V33.7987C37 33.052 37 32.6786 36.8547 32.3934C36.7268 32.1425 36.5229 31.9385 36.272 31.8107C35.9868 31.6654 35.6134 31.6654 34.8667 31.6654H15.1333C14.3866 31.6654 14.0132 31.6654 13.728 31.8107C13.4771 31.9385 13.2732 32.1425 13.1453 32.3934C13 32.6786 13 33.052 13 33.7987ZM24.5372 13.1016L14.6705 15.2942C14.0745 15.4266 13.7764 15.4929 13.554 15.6531C13.3577 15.7945 13.2036 15.9866 13.1082 16.2088C13 16.4608 13 16.7661 13 17.3767L13 18.8654C13 19.6121 13 19.9855 13.1453 20.2707C13.2732 20.5216 13.4771 20.7256 13.728 20.8534C14.0132 20.9987 14.3866 20.9987 15.1333 20.9987H34.8667C35.6134 20.9987 35.9868 20.9987 36.272 20.8534C36.5229 20.7256 36.7268 20.5216 36.8547 20.2707C37 19.9855 37 19.6121 37 18.8654V17.3767C37 16.7661 37 16.4608 36.8918 16.2088C36.7964 15.9866 36.6423 15.7945 36.446 15.6531C36.2236 15.4929 35.9255 15.4266 35.3295 15.2942L25.4628 13.1016C25.2901 13.0632 25.2037 13.044 25.1165 13.0363C25.039 13.0296 24.961 13.0296 24.8835 13.0363C24.7963 13.044 24.7099 13.0632 24.5372 13.1016Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(context).offerDocumentsBankStatements,
          actionText: "Request",
          actionIcon: Icons.notifications_none_outlined,
        ),
      ],
    );
  }

  Widget _documentRow({
    required String icon,
    required String title,
    required String actionText,
    required IconData actionIcon,
  }) {
    return Row(
      children: [
        SvgPicture.string(icon),
        12.horizontalSpace,
        Expanded(
          child: Text(
            title,
            style: AppTextStyleSU.regular18(AppColors.primaryColor),
          ),
        ),
        Row(
          children: [
            Icon(
              actionIcon,
              size: 20.sp,
              color:
                  actionText == "Request"
                      ? AppColors.blueSegment
                      : AppColors.primaryColor,
            ),
            6.horizontalSpace,
            Text(
              actionText == "Request"
                  ? AppLocalizations.of(context).offerDocumentsRequest
                  : AppLocalizations.of(context).offerDocumentsView,
              style: AppTextStyleSU.regular14(
                actionText == "Request"
                    ? AppColors.blueSegment
                    : AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
