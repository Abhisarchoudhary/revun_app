import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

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
  final List<String> _featureOptions = [
    'Search',
    'Chat',
    'Payments',
    'Profile',
  ];

  // Step 3
  final TextEditingController _improvementController = TextEditingController();

  // Step 4
  double _recommendationScore = 3.0; // Default middle value

  @override
  void dispose() {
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
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Send feeback"),
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER SECTION (Static across all steps) ---
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'May we read you heart?', // Kept text exactly as in image
                    style: AppTextStyleSU.bold20(AppColors.primaryColor),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Your invaluable feedback will help us improve the product experience.',
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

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
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // End/Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        // This button seems to act as "Submit" or "Close" based on context
                        // For this demo, let's treat it as Next/Finish
                        _nextStep();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.primaryColor,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _currentStep == _totalSteps - 1
                            ? 'Submit feedback'
                            : 'End feedback form',
                        style: AppTextStyleSU.bold16(AppColors.primaryColor),
                      ),
                    ),
                  ),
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
    );
  }

  // --- STEP 1: RATING & CHIPS ---
  Widget _buildCardContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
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
              'How is your experience with HomeSwipe?',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.bold16(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),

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
                    color: AppColors.warningColor,
                    size: 36,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                );
              }),
            ),
            const SizedBox(height: 30),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'What did you like the most?',
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ),
            const SizedBox(height: 12),

            // Filter Chips
            Wrap(
              spacing: 8,
              runSpacing: 10,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.backButtonBorderColor,
                          ),
                        ),
                        child: Text(
                          option,
                          style: TextStyle(
                            fontSize: 13,
                            color:
                                isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.subTextColor,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 30),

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
              'Which feature do you find most helpful?',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.bold16(AppColors.primaryColor),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                  'Select',
                  style: AppTextStyleSU.regular16(AppColors.lightText),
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
                    return 'Please select gender.';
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
                    color: AppColors.primaryColor,
                  ),
                  iconSize: 24,
                ),
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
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
            const SizedBox(height: 20),

            // Optional Text Input
            TextField(
              controller: _featureDetailController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Add more details (optional)',
                hintStyle: TextStyle(
                  color: AppColors.subTextColor.withOpacity(0.5),
                  fontSize: 14,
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
            const SizedBox(height: 30),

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
              'What should we improve on our app?',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.bold16(AppColors.primaryColor),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: _improvementController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Specific features, design, services,...',
                hintStyle: TextStyle(
                  color: AppColors.subTextColor.withOpacity(0.5),
                  fontSize: 14,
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
            const SizedBox(height: 30),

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
              'How likely are you to recommend us?',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.bold16(AppColors.primaryColor),
            ),
            const SizedBox(height: 40),

            // Slider with Labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                children: [
                  Text(
                    '1',
                    style: AppTextStyleSU.bold16(AppColors.subTextColor),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primaryColor,
                        inactiveTrackColor: AppColors.backButtonBorderColor,
                        thumbColor: AppColors.primaryColor,
                        trackHeight: 4.0,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 10.0,
                        ),
                        overlayColor: AppColors.primaryColor.withOpacity(0.2),
                      ),
                      child: Slider(
                        value: _recommendationScore,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: _recommendationScore.round().toString(),
                        onChanged: (double value) {
                          setState(() {
                            _recommendationScore = value;
                          });
                        },
                      ),
                    ),
                  ),
                  Text(
                    '5',
                    style: AppTextStyleSU.bold16(AppColors.subTextColor),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text(
              'And the last one!',
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
            const SizedBox(height: 30),

            _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  // Helper for the "Skip" button found in every step
  Widget _buildSkipButton() {
    return OutlinedButton(
      onPressed: _skipStep,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
        side: const BorderSide(color: AppColors.primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        'Skip',
        style: AppTextStyleSU.bold16(
          AppColors.primaryColor,
        ).copyWith(fontSize: 14),
      ),
    );
  }
}
