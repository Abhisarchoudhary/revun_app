import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FeedbackWizardScreen extends StatefulWidget {
  const FeedbackWizardScreen({super.key});

  @override
  State<FeedbackWizardScreen> createState() => _FeedbackWizardScreenState();
}

class _FeedbackWizardScreenState extends State<FeedbackWizardScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 4;

  // --- STATE VARIABLES FOR INPUTS ---
  // Step 1
  int _rating = 0;
  final List<String> _selectedChips = [];
  final List<String> _chipOptions = [
    'App functionality',
    'Customer support',
    'Product experience',
    'Services',
  ];

  // Step 2
  String? _selectedFeature;
  final TextEditingController _featureDetailController =
      TextEditingController();
  final FocusNode _featureDetailFocusNode = FocusNode();
  final List<String> _featureOptions = [
    'Property search',
    'Roommate search & management',
    'In-app chats',
    'Wallet & payments',
    'User authenticity',
    'Maintenance report & service',
    'Customer support',
  ];

  // Step 3
  final TextEditingController _improvementController = TextEditingController();
  final FocusNode _improvementFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  // Step 4
  double _recommendationScore = 3.0; // Default middle value

  @override
  void initState() {
    super.initState();
    _featureDetailFocusNode.addListener(_updateKeyboardVisibility);
    _improvementFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _featureDetailFocusNode.hasFocus || _improvementFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _featureDetailFocusNode.removeListener(_updateKeyboardVisibility);
    _improvementFocusNode.removeListener(_updateKeyboardVisibility);
    _featureDetailFocusNode.dispose();
    _improvementFocusNode.dispose();
    _pageController.dispose();
    _featureDetailController.dispose();
    _improvementController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Logic for "End feedback form" or Final submission
      print("Feedback Submitted!");
      // Reset or Navigate away
    }
  }

  void _skipStep() {
    _nextStep();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).userFeedbackSendFeedback,
      ),
      body: Stack(
        children: [
          SafeArea(
        child: Column(
          children: [
            // --- HEADER SECTION (Static across all steps) ---
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).userFeedbackWinterSurveyTitle,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).userFeedbackSubtitle,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),

            12.verticalSpace,

            // --- DYNAMIC CONTENT (PageView) ---
            Expanded(
              child: PageView(
                controller: _pageController,
                physics:
                    const NeverScrollableScrollPhysics(), // Disable swipe to enforce buttons
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                  _buildStep4(),
                ],
              ),
            ),

            // --- BOTTOM BAR SECTION ---
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // End/Submit Button
                  AppCommonOutlineButton(
                    width: double.infinity,
                    height: 50,
                    borderRadius: BorderRadius.circular(12),
                    borderWidth: 1.5,
                    text:
                        _currentStep == _totalSteps - 1
                            ? AppLocalizations.of(
                              context,
                            ).userFeedbackSubmitFeedback
                            : AppLocalizations.of(
                              context,
                            ).userFeedbackEndFeedbackForm,
                    onPressed: () {
                      _nextStep();
                    },
                  ),
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 50,
                  //   child: OutlinedButton(
                  //     onPressed: () {
                  //       // This button seems to act as "Submit" or "Close" based on context
                  //       // For this demo, let's treat it as Next/Finish
                  //       _nextStep();
                  //     },
                  //     style: OutlinedButton.styleFrom(
                  //       side: const BorderSide(
                  //         color: AppColors.primaryColor,
                  //         width: 1.5,
                  //       ),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //     ),
                  //     child: Text(
                  //       _currentStep == _totalSteps - 1
                  //           ? 'Submit feedback'
                  //           : 'End feedback form',
                  //       style: AppTextStyleSU.semiBold16(
                  //         AppColors.primaryColor,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 20),

                  // Progress Indicators
                  Row(
                    children: List.generate(_totalSteps, (index) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color:
                                index <= _currentStep
                                    ? AppColors.primaryColor
                                    : const Color(0xFFE4E9F2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [
                  _featureDetailFocusNode,
                  _improvementFocusNode,
                ],
              ),
            ),
        ],
      ),
    );
  }

  // --- STEP 1: RATING & CHIPS ---
  Widget _buildCardContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.backButtonBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: _buildCardContainer(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context).userFeedbackWhatYourHeartSays,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).userFeedbackExperienceQuestion,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryColor,
              ).copyWith(height: 1.2),
            ),
            30.verticalSpace,

            // Star Rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () => setState(() => _rating = index + 1),
                  icon: Icon(
                    index < _rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.yellowColor,

                    size: 40.sp,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                );
              }),
            ),
            30.verticalSpace,

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context).userFeedbackWhatDidYouLikeMost,
                style: AppTextStyleSU.regular18(AppColors.subTextColor),
              ),
            ),
            16.verticalSpace,

            // Filter Chips
            Wrap(
              spacing: 8.w,
              runSpacing: 8.w,
              children:
                  _chipOptions.map((option) {
                    final isSelected = _selectedChips.contains(option);
                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedChips.remove(option);
                          } else {
                            _selectedChips.add(option);
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            width: 1.5,
                            color:
                                isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.backButtonBorderColor,
                          ),
                        ),
                        child: Text(
                          option,
                          style: AppTextStyleSU.regular16(
                            isSelected
                                ? AppColors.primaryColor
                                : AppColors.subTextColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
            16.verticalSpace,

            // Skip Button
            _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  // --- STEP 2: DROPDOWN & TEXT INPUT ---
  Widget _buildStep2() {
    return SingleChildScrollView(
      child: _buildCardContainer(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context).userFeedbackWhatYourHeartSays,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).userFeedbackHelpfulFeatureQuestion,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryColor,
              ).copyWith(height: 1.2),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.backButtonBorderColor),
              ),
              // decoration: BoxDecoration(
              //   border: Border.all(
              //     color:
              //         hasValue
              //             ? AppColors.lightText
              //             : AppColors.backButtonBorderColor,
              //     width: 1.5,
              //   ),
              //   borderRadius: BorderRadius.circular(8.r),
              // ),
              child: DropdownButtonFormField2<String>(
                isExpanded: true,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                ),
                hint: Text(
                  AppLocalizations.of(context).userFeedbackSelectHint,
                  style: AppTextStyleSU.regular18(
                    AppColors.buttonDisabledColor,
                  ),
                ),
                value: _selectedFeature,
                items:
                    _featureOptions.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                validator: (value) {
                  if (value == null) {
                    return AppLocalizations.of(
                      context,
                    ).userFeedbackPleaseSelectFeature;
                  }
                  return null;
                },
                onChanged: (newValue) {
                  setState(() {
                    _selectedFeature = newValue;
                  });
                },
                buttonStyleData: const ButtonStyleData(
                  padding: EdgeInsets.only(right: 8),
                ),
                iconStyleData: const IconStyleData(
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.subTextColor2,
                  ),
                  iconSize: 24,
                ),
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(0),
                      topRight: Radius.circular(0),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    color: Colors.white,
                  ),
                  elevation: 4,
                  offset: const Offset(0, 0),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
            // Dropdown
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 16),
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(12),
            //     border: Border.all(color: AppColors.backButtonBorderColor),
            //   ),
            //   child: DropdownButtonHideUnderline(
            //     child: DropdownButton<String>(
            //       value: _selectedFeature,
            //       hint: Text(
            //         '-- Select --',
            //         style: TextStyle(
            //           color: AppColors.subTextColor.withOpacity(0.7),
            //         ),
            //       ),
            //       isExpanded: true,
            //       icon: const Icon(
            //         Icons.keyboard_arrow_down,
            //         color: AppColors.subTextColor,
            //       ),
            //       items:
            //           _featureOptions.map((String value) {
            //             return DropdownMenuItem<String>(
            //               value: value,
            //               child: Text(value),
            //             );
            //           }).toList(),
            //       onChanged: (newValue) {
            //         setState(() {
            //           _selectedFeature = newValue;
            //         });
            //       },
            //     ),
            //   ),
            // ),
            16.verticalSpace,

            // Optional Text Input
            TextField(
              controller: _featureDetailController,
              focusNode: _featureDetailFocusNode,
              textInputAction: TextInputAction.done,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).userFeedbackAddMoreDetails,
                hintStyle: AppTextStyleSU.regular18(
                  AppColors.buttonDisabledColor,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryColor),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            16.verticalSpace,

            _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  // --- STEP 3: IMPROVEMENT TEXT INPUT ---
  Widget _buildStep3() {
    return SingleChildScrollView(
      child: _buildCardContainer(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context).userFeedbackWhatYourHeartSays,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).userFeedbackImproveQuestion,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: _improvementController,
              focusNode: _improvementFocusNode,
              textInputAction: TextInputAction.done,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).userFeedbackImproveHint,
                hintStyle: AppTextStyleSU.regular18(
                  AppColors.buttonDisabledColor,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryColor),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            16.verticalSpace,

            _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  // --- STEP 4: RECOMMENDATION SLIDER ---
  Widget _buildStep4() {
    return SingleChildScrollView(
      child: _buildCardContainer(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context).userFeedbackWhatYourHeartSays,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).userFeedbackRecommendQuestion,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 40),

            // Slider with Labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '1',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.subTextColor,
                        ),
                      ),
                      Text(
                        '5',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.subTextColor,
                        ),
                      ),
                    ],
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.primaryColor,
                            inactiveTrackColor: AppColors.backButtonBorderColor,
                            thumbColor: AppColors.selectedBGColor,
                            trackHeight: 5.0,
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 0,
                            ),
                            trackShape: const RectangularSliderTrackShape(),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 10.0,
                            ),
                            // overlayColor: AppColors.primaryColor.withOpacity(
                            //   0.2,
                            // ),
                          ),
                          child: Slider(
                            value: _recommendationScore,
                            min: 1,
                            max: 5,
                            divisions: 4,
                            // label: _recommendationScore.round().toString(),
                            onChanged: (double value) {
                              setState(() {
                                _recommendationScore = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context).userFeedbackNotLikely,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                      Text(
                        AppLocalizations.of(context).userFeedbackVeryLikely,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            30.verticalSpace,
            Text(
              AppLocalizations.of(context).userFeedbackAndTheLastOne,
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
            20.verticalSpace,

            _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  // Helper for the "Skip" button found in every step
  Widget _buildSkipButton() {
    return AppCommonOutlineButton(
      height: 36.h,
      width: 80.w,
      borderRadius: BorderRadius.circular(12),
      borderWidth: 1.5,
      text: AppLocalizations.of(context).skip,
      onPressed: () {
        _nextStep();
      },
    );
  }
}
