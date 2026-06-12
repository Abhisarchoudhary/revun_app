import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/schedule_tour/intrested_in_property_view.dart';
import 'package:revun/models/tour_and_task/agent_rating_model.dart';
import 'package:revun/models/tour_details_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RateTheTourView extends StatefulWidget {
  final TourDetailsData tourDetails;

  const RateTheTourView({super.key, required this.tourDetails});

  @override
  State<RateTheTourView> createState() => _RateTheTourViewState();
}

class _RateTheTourViewState extends State<RateTheTourView> {
  final ValueNotifier<int> _rating = ValueNotifier(0);
  final ValueNotifier<Set<String>> _selectedTags = ValueNotifier({});

  static const List<String> _feedbackTags = [
    'Friendly & Helpful',
    'On Time',
    'Knowledgeable',
    'Unprofessional',
    'Rushed the Tour',
    "Didn't show all areas",
  ];

  String get _agentName => widget.tourDetails.agent?.name ?? 'Agent';

  bool _isSubmitting = false;

  @override
  void dispose() {
    _rating.dispose();
    _selectedTags.dispose();
    super.dispose();
  }

  Future<void> _submitReview(int rating, Set<String> tags) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    try {
      await TourAndTaskServices.submitAgentRating(
        AgentRatingModel(
          agentId: widget.tourDetails.agent?.id ?? '',
          tourId: widget.tourDetails.id ?? '',
          type: "TOUR",
          rating: rating,
          tags: tags.toList(),
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => InterestedInPropertyView(
                tourDetails: widget.tourDetails,
                showFeedbackDialog: true,
              ),
        ),
      );
    } finally {
      _isSubmitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    print("propertyDetails ==>> ${widget.tourDetails.property?.thumbnailUrl}");
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            39.verticalSpace,
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAgentProfile(),
                    48.verticalSpace,
                    _buildExperienceSection(),
                    40.verticalSpace,
                    _buildStarRating(),
                    40.verticalSpace,
                    _buildFeedbackTags(),
                  ],
                ),
              ),
            ),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          const Spacer(),
          Text(
            AppLocalizations.of(context).scheduleTourRateYourTour,
            style: AppTextStyleSU.bold16(AppColors.primaryText),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40.r,
                  height: 40.r,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.close,
                    size: 24.sp,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentProfile() {
    final agentPhoto = widget.tourDetails.agent?.profilePhoto;
    return Column(
      children: [
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 54.r,
                  backgroundImage:
                      (agentPhoto != null && agentPhoto.isNotEmpty)
                          ? NetworkImage(agentPhoto)
                          : AssetImage(ImagePath.profileImage1)
                              as ImageProvider,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: SvgPicture.string(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.9683 0.921857C11.5559 0.396818 12.4441 0.396818 13.0317 0.921857L15.2239 2.88069C15.4854 3.11437 15.8185 3.25234 16.1687 3.27203L19.1039 3.43706C19.8907 3.48129 20.5187 4.10933 20.5629 4.89608L20.728 7.83132C20.7477 8.18148 20.8856 8.51458 21.1193 8.77609L23.0781 10.9683C23.6032 11.5559 23.6032 12.4441 23.0781 13.0317L21.1193 15.2239C20.8856 15.4854 20.7477 15.8185 20.728 16.1687L20.5629 19.1039C20.5187 19.8907 19.8907 20.5187 19.1039 20.5629L16.1687 20.728C15.8185 20.7477 15.4854 20.8856 15.2239 21.1193L13.0317 23.0781C12.4441 23.6032 11.5559 23.6032 10.9683 23.0781L8.77609 21.1193C8.51458 20.8856 8.18148 20.7477 7.83132 20.728L4.89608 20.5629C4.10933 20.5187 3.48129 19.8907 3.43706 19.1039L3.27203 16.1687C3.25234 15.8185 3.11437 15.4854 2.88069 15.2239L0.921857 13.0317C0.396818 12.4441 0.396818 11.5559 0.921857 10.9683L2.88069 8.77609C3.11437 8.51458 3.25234 8.18148 3.27203 7.83132L3.43706 4.89608C3.48129 4.10933 4.10933 3.48129 4.89608 3.43706L7.83132 3.27203C8.18148 3.25234 8.51458 3.11437 8.77609 2.88069L10.9683 0.921857Z" fill="#0086FF"/>
<path d="M17.2665 8.10155C17.054 7.87053 16.7735 7.74219 16.4759 7.74219C16.1784 7.74219 15.8979 7.87053 15.6854 8.10155L10.4744 13.8171L8.8677 12.0545C8.65518 11.8235 8.37466 11.6952 8.07713 11.6952C7.7796 11.6952 7.49907 11.8235 7.28655 12.0545C6.86151 12.5166 6.86151 13.2695 7.28655 13.7316L9.68378 16.3669C9.8963 16.5979 10.1768 16.7262 10.4744 16.7262C10.7719 16.7262 11.0524 16.5979 11.2649 16.3669L17.2665 9.78713C17.6915 9.32509 17.6915 8.57214 17.2665 8.10155Z" fill="white"/>
</svg>
''',
                  ),
                ),
              ],
            ),
            16.horizontalSpace,
            Text(
              _agentName,
              style: AppTextStyleSU.bold20(AppColors.primaryText),
            ),
          ],
        ),
        32.verticalSpace,
        _buildQuickMetrics(),
      ],
    );
  }

  Widget _buildQuickMetrics() {
    return Row(
      children: [
        _buildMetricItem(
          '4.7',
          AppLocalizations.of(context).scheduleTourMetricRating,
          '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
        ),
        _buildDivider(),
        _buildMetricItem(
          '1,358',
          AppLocalizations.of(context).scheduleTourMetricTours,
          '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.75 16.5V6C3.75 3.879 3.75 2.81775 4.40925 2.15925C5.06775 1.5 6.129 1.5 8.25 1.5H9.75C11.871 1.5 12.9323 1.5 13.5908 2.15925C14.25 2.81775 14.25 3.879 14.25 6V16.5H3.75Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.25 16.5H15.75M9 3.75V9.75M12 6.75H6M6 8.25V5.25C6 4.00875 6.25875 3.75 7.5 3.75H10.5C11.7412 3.75 12 4.00875 12 5.25V8.25C12 9.49125 11.7412 9.75 10.5 9.75H7.5C6.25875 9.75 6 9.49125 6 8.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.00527 12.75H5.99927" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        ),
        _buildDivider(),
        _buildMetricItem(
          '6',
          AppLocalizations.of(context).scheduleTourMetricListings,
          '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_31420_39145)">
<path d="M8.62432 1.56797L14.6407 6.31685C14.7947 6.43818 14.907 6.60448 14.9621 6.79263C15.0171 6.98077 15.0121 7.18139 14.9479 7.36657C14.8836 7.55176 14.7631 7.7123 14.6033 7.82585C14.4436 7.9394 14.2523 8.00032 14.0563 8.00013H13.5993V10.4498C13.5993 12.4292 13.5993 13.4195 12.9841 14.034C12.3695 14.6493 11.3792 14.6493 9.39982 14.6493H6.60019C4.62084 14.6493 3.63047 14.6493 3.01595 14.034C2.40073 13.4195 2.40073 12.4292 2.40073 10.4498V8.00013H1.94369C1.74766 8.00032 1.55645 7.9394 1.39666 7.82585C1.23687 7.7123 1.11645 7.55176 1.05215 7.36657C0.987858 7.18139 0.982886 6.98077 1.03793 6.79263C1.09298 6.60448 1.2053 6.43818 1.35927 6.31685L7.37568 1.56797C7.55353 1.42764 7.77346 1.35132 8 1.35132C8.22654 1.35132 8.44648 1.42764 8.62432 1.56797Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.74954 14.6491V11.4995C9.74954 10.8451 9.74954 10.5183 9.60886 10.2747C9.51672 10.1151 9.3842 9.98258 9.22461 9.89044C8.98104 9.74976 8.65419 9.74976 7.99977 9.74976C7.34536 9.74976 7.0185 9.74976 6.77493 9.89044C6.61535 9.98258 6.48282 10.1151 6.39068 10.2747C6.25 10.5183 6.25 10.8451 6.25 11.4995V14.6491" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_31420_39145">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
        ),
      ],
    );
  }

  Widget _buildMetricItem(String value, String label, String icon) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTextStyleSU.regular18(AppColors.primaryText)),
          8.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.string(icon),
              4.horizontalSpace,
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  label,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 32.h, width: 1, color: AppColors.fieldBorderColor);
  }

  Widget _buildExperienceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourTellUsYourExperience,
          style: AppTextStyleSU.bold20(AppColors.primaryText),
        ),
        12.verticalSpace,
        Text(
          'How was your experience with $_agentName?',
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
      ],
    );
  }

  Widget _buildStarRating() {
    return ValueListenableBuilder<int>(
      valueListenable: _rating,
      builder: (context, rating, _) {
        return Row(
          children: List.generate(5, (index) {
            final isFilled = index < rating;
            return GestureDetector(
              onTap: () => _rating.value = index + 1,
              child: Padding(
                padding: EdgeInsets.only(right: index < 4 ? 12.w : 0),
                child: SvgPicture.string(
                  isFilled ? _filledStarSvg : _emptyStarSvg,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildFeedbackTags() {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _selectedTags,
      builder: (context, tags, _) {
        return Wrap(
          spacing: 15.w,
          runSpacing: 8.h,
          children:
              _feedbackTags.map((tag) {
                final isSelected = tags.contains(tag);
                return GestureDetector(
                  onTap: () {
                    final updated = Set<String>.from(tags);
                    if (isSelected) {
                      updated.remove(tag);
                    } else {
                      updated.add(tag);
                    }
                    _selectedTags.value = updated;
                  },
                  child: Container(
                    width: 173.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      color:
                          isSelected ? const Color(0xFFF6F9FE) : Colors.white,
                      borderRadius: BorderRadius.circular(48.r),
                      border: Border.all(
                        color:
                            isSelected
                                ? AppColors.newPrimaryColor
                                : AppColors.fieldBorderColor,
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      tag,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: ValueListenableBuilder<int>(
          valueListenable: _rating,
          builder: (context, rating, _) {
            return ValueListenableBuilder<Set<String>>(
              valueListenable: _selectedTags,
              builder: (context, tags, _) {
                final isEnabled = rating > 0 && tags.isNotEmpty;
                return GestureDetector(
                  onTap: isEnabled ? () => _submitReview(rating, tags) : null,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color:
                          isEnabled
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      AppLocalizations.of(context).scheduleTourSubmitReview,
                      style: AppTextStyleSU.bold18(
                        isEnabled
                            ? Colors.white
                            : AppColors.disableButtonTextColor,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  static const _filledStarSvg =
      '''<svg width="46" height="44" viewBox="0 0 46 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M23 36.8487L34.1547 43.601C36.1974 44.8385 38.6972 43.0092 38.1596 40.6956L35.2029 27.998L45.0674 19.4432C46.8683 17.8829 45.9007 14.9237 43.5353 14.7354L30.5529 13.6325L25.4728 1.63428C24.559 -0.54476 21.441 -0.54476 20.5272 1.63428L15.4471 13.6056L2.46466 14.7085C0.099337 14.8968 -0.868297 17.856 0.932577 19.4163L10.7971 27.9711L7.84041 40.6687C7.30283 42.9823 9.80255 44.8116 11.8453 43.5741L23 36.8487Z" fill="#176FEB"/>
</svg>''';

  static const _emptyStarSvg =
      '''<svg width="46" height="44" viewBox="0 0 46 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.6338 2.09863C22.1362 0.900779 23.8638 0.900779 24.3662 2.09863L24.3682 2.10254L29.4482 14.1006L29.7305 14.7666L30.4512 14.8281L43.4336 15.9307L43.4404 15.9316C44.7358 16.035 45.284 17.6673 44.2812 18.5361V18.5371L34.417 27.0918L33.8701 27.5654L34.0342 28.2705L36.9912 40.9678C37.2897 42.2546 35.9037 43.2572 34.7764 42.5742L23.6211 35.8223L23.001 35.4463L22.3809 35.8213L11.2256 42.5469L11.2236 42.5479C10.1314 43.2095 8.79712 42.2888 8.98633 41.0605L9.00879 40.9404L11.9658 28.2432L12.1299 27.5381L11.583 27.0645L1.71875 18.5098C0.715941 17.6409 1.26415 16.0077 2.55957 15.9043H2.56641L15.5488 14.8008L16.2695 14.7402L16.5518 14.0742L21.6318 2.10352L21.6338 2.09863Z" stroke="#99A1AF" stroke-width="2.4"/>
</svg>''';
}
