import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ResumeJobBoard extends StatefulWidget {
  const ResumeJobBoard({super.key});

  @override
  State<ResumeJobBoard> createState() => _ResumeJobBoardState();
}

class _ResumeJobBoardState extends State<ResumeJobBoard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _finalizeResumeApplication();
    });
  }

  Future<void> _finalizeResumeApplication() async {
    final resumeId = ResumeParsedDataStore.resumeId;
    if (resumeId == null || resumeId.isEmpty) {
      log('Resume finalize skipped: no resume id available');
      return;
    }

    final fetchResponse = await AuthServices.getJobseekerResume(resumeId);
    log('Resume fetch response: $fetchResponse');

    final parsed = ResumeParsedDataStore.data;
    if (parsed == null) {
      log('Resume apply skipped: no parsed data available');
      return;
    }

    final body = <String, dynamic>{
      if (parsed.firstName.isNotEmpty) 'first_name': parsed.firstName,
      if (parsed.lastName.isNotEmpty) 'last_name': parsed.lastName,
      if (parsed.email.isNotEmpty) 'email': parsed.email,
      if (parsed.phone.isNotEmpty) 'phone': parsed.phone,
      if (parsed.countryCode.isNotEmpty) 'country_code': parsed.countryCode,
      'work_experience': parsed.workExperience
          .map((e) => {
                'company': e.company,
                'title': e.title,
                'start_date': e.startDate,
                'end_date': e.endDate,
                'description': e.description,
              })
          .toList(),
      'education': parsed.education
          .map((e) => {
                'school': e.school,
                'degree': e.degree,
                'field': e.field,
                'start_date': e.startDate,
                'end_date': e.endDate,
                'grade': e.grade,
              })
          .toList(),
    };

    final applyResponse =
        await AuthServices.applyJobseekerResume(resumeId, body);
    log('Resume apply response: $applyResponse');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).jobBoardTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        leading: null,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildWhyWorkSection(),
            _buildDashboardSection(),
            _buildViewDashboardButton(),
            _buildOpenOpportunities(),
            _buildSearchBar(),
            ..._buildJobCards(),
            32.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).jobBoardMarketplaceTitle,
            style: AppTextStyleSU.regular18(
              AppColors.primaryText,
            ).copyWith(fontSize: 32.sp, height: 1.2, letterSpacing: -0.5),
          ),
          8.verticalSpace,
          Text(
            AppLocalizations.of(context).jobBoardMarketplaceSubtitle,
            style: AppTextStyleSU.regular14(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.384, height: 1.36),
          ),
        ],
      ),
    );
  }

  Widget _buildWhyWorkSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: const LinearGradient(
            begin: Alignment(-0.7, -0.5),
            end: Alignment(0.9, 0.5),
            colors: [Color(0x0D0066FF), Color(0x0DFFFFFF)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).jobBoardWhyWorkTitle,
              style: AppTextStyleSU.regular18(
                AppColors.primaryText,
              ).copyWith(fontSize: 20.sp),
            ),
            16.verticalSpace,
            _buildBulletPoint(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_206_18016)">
<path d="M12.4756 6.2526C12.4756 6.2526 12.8923 6.2526 13.3089 7.08594C13.3089 7.08594 14.6323 5.0026 15.8089 4.58594M15.8289 12.5376L15.8539 16.3293C15.8334 16.8692 15.6042 17.3801 15.2145 17.7544C14.8248 18.1287 14.3051 18.3372 13.7648 18.3359H4.49395C4.22003 18.3364 3.94871 18.2829 3.69548 18.1784C3.44224 18.074 3.21206 17.9207 3.01806 17.7274C2.82406 17.534 2.67006 17.3043 2.56483 17.0514C2.4596 16.7985 2.40522 16.5274 2.40478 16.2534L2.47645 10.8651M7.48395 5.01344L4.28978 4.9601C3.92918 4.95097 3.57532 5.05878 3.28107 5.26741C2.98682 5.47605 2.76798 5.7743 2.65728 6.1176L1.74311 8.96427C1.63478 9.30094 1.62728 9.66844 1.80728 9.97344C2.46145 11.0851 4.21895 12.6018 7.01395 10.9718M6.20478 9.44677C6.52978 10.5034 7.80478 12.3576 10.4048 11.2834" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.3333 5.84797C18.3339 6.39645 18.2265 6.93968 18.0172 7.44663C17.8078 7.95358 17.5006 8.41431 17.1131 8.80249C16.7256 9.19067 16.2654 9.4987 15.7589 9.70897C15.2523 9.91924 14.7093 10.0276 14.1608 10.028C13.6123 10.0276 13.0693 9.91924 12.5627 9.70897C12.0561 9.4987 11.5959 9.19067 11.2085 8.80249C10.821 8.41431 10.5138 7.95358 10.3044 7.44663C10.095 6.93968 9.98763 6.39645 9.98828 5.84797C9.98763 5.29949 10.095 4.75626 10.3044 4.24931C10.5138 3.74236 10.821 3.28163 11.2085 2.89345C11.5959 2.50527 12.0561 2.19724 12.5627 1.98697C13.0693 1.77669 13.6123 1.6683 14.1608 1.66797C14.7093 1.6683 15.2523 1.77669 15.7589 1.98697C16.2654 2.19724 16.7256 2.50527 17.1131 2.89345C17.5006 3.28163 17.8078 3.74236 18.0172 4.24931C18.2265 4.75626 18.3339 5.29949 18.3333 5.84797Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</g>
<defs>
<clipPath id="clip0_206_18016">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
              AppLocalizations.of(context).jobBoardBenefitVerifiedJobs,
            ),
            16.verticalSpace,
            _buildBulletPoint(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.66602 9.9987C1.66602 6.8562 1.66602 5.28453 2.64268 4.3087C3.61935 3.33286 5.19018 3.33203 8.33268 3.33203H11.666C14.8085 3.33203 16.3802 3.33203 17.356 4.3087C18.3318 5.28536 18.3327 6.8562 18.3327 9.9987C18.3327 13.1412 18.3327 14.7129 17.356 15.6887C16.3793 16.6645 14.8085 16.6654 11.666 16.6654H8.33268C5.19018 16.6654 3.61852 16.6654 2.64268 15.6887C1.66685 14.712 1.66602 13.1412 1.66602 9.9987Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.49935 10.4167C6.94681 10.4167 6.41691 10.1972 6.02621 9.80647C5.63551 9.41577 5.41602 8.88587 5.41602 8.33333C5.41602 7.7808 5.63551 7.25089 6.02621 6.86019C6.41691 6.46949 6.94681 6.25 7.49935 6.25C8.05188 6.25 8.58179 6.46949 8.97249 6.86019C9.36319 7.25089 9.58268 7.7808 9.58268 8.33333C9.58268 8.88587 9.36319 9.41577 8.97249 9.80647C8.58179 10.1972 8.05188 10.4167 7.49935 10.4167ZM7.49935 10.4167C8.3834 10.4167 9.23125 10.7679 9.85637 11.393C10.4815 12.0181 10.8327 12.8659 10.8327 13.75M7.49935 10.4167C6.61529 10.4167 5.76745 10.7679 5.14233 11.393C4.5172 12.0181 4.16602 12.8659 4.16602 13.75M12.4993 7.5H15.8327M12.4993 10H15.8327" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              AppLocalizations.of(context).jobBoardBenefitApplyOnce,
            ),
            16.verticalSpace,
            _buildBulletPoint(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.4993 1.66797V3.36396M5.83268 1.66797V3.36379M16.666 10.0013C16.666 6.8588 16.666 5.28714 15.6893 4.3113C14.7127 3.33547 13.1418 3.33464 9.99935 3.33464H8.33268C5.19018 3.33464 3.61852 3.33464 2.64268 4.3113C1.66685 5.28797 1.66602 6.8588 1.66602 10.0013V11.668C1.66602 14.8105 1.66602 16.3821 2.64268 17.358C3.61935 18.3338 5.19018 18.3346 8.33268 18.3346M1.66602 8.33464H16.666" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.333 13.7507C18.333 13.8738 18.2961 13.994 18.2272 14.0959C18.1582 14.1977 18.0604 14.2766 17.9462 14.3224L14.5528 15.6791C14.0371 15.885 13.4619 15.885 12.9462 15.6791L9.55283 14.3224C9.43863 14.2766 9.34075 14.1977 9.27181 14.0959C9.20286 13.994 9.16602 13.8738 9.16602 13.7507C9.16602 13.6277 9.20286 13.5075 9.27181 13.4056C9.34075 13.3037 9.43863 13.2248 9.55283 13.1791L12.9462 11.8224C13.4619 11.6165 14.0371 11.6165 14.5528 11.8224L17.9462 13.1791C18.0604 13.2248 18.1582 13.3037 18.2272 13.4056C18.2961 13.5075 18.333 13.6277 18.333 13.7507ZM18.333 13.7507L18.3328 16.2507" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.25 15V16.795C11.25 17.2033 11.5133 17.595 11.9825 17.8825C12.4508 18.1708 13.0867 18.3333 13.75 18.3333C14.4133 18.3333 15.0492 18.1708 15.5175 17.8833C15.9867 17.5942 16.25 17.2025 16.25 16.795V15" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              AppLocalizations.of(context).jobBoardBenefitTrackApplications,
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).jobBoardTrustedBy,
              style: AppTextStyleSU.regular14(
                AppColors.secondaryText,
              ).copyWith(letterSpacing: 0.384, height: 1.36),
            ),
            8.verticalSpace,
            GestureDetector(
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Text(
                  AppLocalizations.of(context).jobBoardLearnHowCareersWork,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.newPrimaryColor,
                  ).copyWith(letterSpacing: 0.32),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String icon, String text) {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r)),
          alignment: Alignment.center,
          child: SvgPicture.string(icon),
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
            ).copyWith(letterSpacing: 0.384, height: 1.43),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          SvgPicture.string(
            '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.9993 21.3333V28M15.9993 21.3333L23.9993 28M15.9993 21.3333L7.99935 28M10.666 9.33333V16M15.9993 12V16M21.3327 14.6667V16M29.3327 4H2.66602M3.99935 4H27.9993V14.9333C27.9993 17.1735 27.9993 18.2936 27.5634 19.1493C27.1799 19.9019 26.568 20.5139 25.8153 20.8974C24.9597 21.3333 23.8396 21.3333 21.5993 21.3333H10.3993C8.15914 21.3333 7.03903 21.3333 6.18339 20.8974C5.43074 20.5139 4.81882 19.9019 4.43532 19.1493C3.99935 18.2936 3.99935 17.1735 3.99935 14.9333V4Z" stroke="#727B8C" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).jobBoardDashboardTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).jobBoardDashboardSubtitle,
                  style: AppTextStyleSU.regular14(
                    AppColors.secondaryText,
                  ).copyWith(letterSpacing: 0.384, height: 1.43),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 24.sp,
            color: AppColors.primaryText,
          ),
        ],
      ),
    );
  }

  Widget _buildViewDashboardButton() {
    return Container(
      width: double.infinity,
      height: 50.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Text(
        AppLocalizations.of(context).jobBoardViewDashboard,
        style: AppTextStyleSU.semiBold18(AppColors.newPrimaryColor),
      ),
    );
  }

  Widget _buildOpenOpportunities() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).jobBoardOpenOpportunitiesTitle,
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryText,
            ).copyWith(fontSize: 20.sp),
          ),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).jobBoardOpenPositionsCount,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.32),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    size: 16.sp,
                    color: AppColors.secondaryText,
                  ),
                  8.horizontalSpace,
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).jobBoardSearchHint,
                      style: AppTextStyleSU.regular14(
                        AppColors.secondaryText,
                      ).copyWith(letterSpacing: 0.32),
                    ),
                  ),
                ],
              ),
            ),
          ),
          8.horizontalSpace,
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(40.r),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.tune, size: 24.sp, color: AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildJobCards() {
    final l10n = AppLocalizations.of(context);
    final jobs = [
      _JobData(
        title: l10n.jobBoardJobPropertyManagerTitle,
        company: l10n.jobBoardJobPropertyManagerCompany,
        salary: l10n.jobBoardSalaryBasePlusCommission,
        location: l10n.jobBoardLocationTorontoHybrid,
        type: l10n.jobBoardTypeFullTime,
        description: l10n.jobBoardJobPropertyManagerDescription,
        timeAgo: l10n.jobBoardPosted2DaysAgo,
      ),
      _JobData(
        title: l10n.jobBoardJobRegionalManagerTitle,
        company: l10n.jobBoardJobRegionalManagerCompany,
        salary: l10n.jobBoardSalary65kTo85k,
        location: l10n.jobBoardLocationTorontoHybrid,
        type: l10n.jobBoardTypeFullTime,
        description: l10n.jobBoardJobRegionalManagerDescription,
        timeAgo: l10n.jobBoardApplied2hAgo,
        isApplied: true,
      ),
      _JobData(
        title: l10n.jobBoardJobRealEstateAgentTitle,
        company: l10n.jobBoardJobRealEstateAgentCompany,
        salary: l10n.jobBoardSalaryCommissionBased,
        location: l10n.jobBoardLocationRemoteWorldwide,
        type: l10n.jobBoardTypePartTime,
        description: l10n.jobBoardJobRealEstateAgentDescription,
        timeAgo: l10n.jobBoardPosted2DaysAgo,
      ),
    ];

    return jobs
        .map(
          (job) => Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            child: _buildJobCard(job),
          ),
        )
        .toList();
  }

  Widget _buildJobCard(_JobData job) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.business,
                  size: 24.sp,
                  color: AppColors.primaryText,
                ),
              ),
              16.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Text(
                      job.company,
                      style: AppTextStyleSU.regular14(
                        AppColors.secondaryText,
                      ).copyWith(letterSpacing: 0.384),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.favorite_border,
                size: 32.sp,
                color: AppColors.primaryText,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Column(
              children: [
                _buildJobDetail(
                  Icons.attach_money,
                  job.salary,
                  const Color(0xFF5EA500),
                ),
                16.verticalSpace,
                _buildJobDetail(
                  Icons.location_on_outlined,
                  job.location,
                  AppColors.primaryText,
                ),
                16.verticalSpace,
                _buildJobDetail(
                  Icons.work_outline,
                  job.type,
                  AppColors.primaryText,
                ),
              ],
            ),
          ),
          Text(
            job.description,
            style: AppTextStyleSU.regular14(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.384),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Text(
                  job.timeAgo,
                  style: AppTextStyleSU.regular14(
                    AppColors.secondaryText,
                  ).copyWith(fontSize: 12.sp, letterSpacing: 0.42),
                ),
              ),
              if (job.isApplied)
                GestureDetector(
                  onTap: () {},
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      AppLocalizations.of(context).jobBoardViewStatus,
                      style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 36.h,
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: AppColors.newPrimaryColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      AppLocalizations.of(context).jobBoardApply,
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetail(IconData icon, String text, Color textColor) {
    return Row(
      children: [
        SizedBox(
          width: 20.w,
          height: 20.h,
          child: Icon(icon, size: 16.sp, color: textColor),
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(
              textColor,
            ).copyWith(letterSpacing: 0.32),
          ),
        ),
      ],
    );
  }
}

class _JobData {
  final String title;
  final String company;
  final String salary;
  final String location;
  final String type;
  final String description;
  final String timeAgo;
  final bool isApplied;

  const _JobData({
    required this.title,
    required this.company,
    required this.salary,
    required this.location,
    required this.type,
    required this.description,
    required this.timeAgo,
    this.isApplied = false,
  });
}
