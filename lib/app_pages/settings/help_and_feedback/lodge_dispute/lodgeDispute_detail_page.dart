// --- MODELS ---
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/lodge_dispute/log_dispute_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PropertyModel {
  final String id;
  final String address;
  final String city;
  final String imageUrl; // Placeholder for logic

  PropertyModel(this.id, this.address, this.city, this.imageUrl);
}

class UserModel {
  final String id;
  final String name;
  final String avatarUrl; // Placeholder for logic

  UserModel(this.id, this.name, this.avatarUrl);
}

class LodgeDisputeDetailsScreen extends StatefulWidget {
  const LodgeDisputeDetailsScreen({super.key});

  @override
  State<LodgeDisputeDetailsScreen> createState() =>
      _LodgeDisputeDetailsScreenState();
}

class _LodgeDisputeDetailsScreenState extends State<LodgeDisputeDetailsScreen> {
  // --- STATE VARIABLES ---

  // 1. Dropdown State
  String? _selectedCoreIssue;
  final List<String> _issueOptions = [
    'Financial Discrepancy',
    'Service Non-Delivery/Quality',
    'Contractual Misrepresentation',
    'Professional Conduct',
  ];

  // 2. Property Selection State
  String? _selectedPropertyId;
  final List<PropertyModel> _properties = [
    PropertyModel(
      '1',
      'Anywhere, in Toronto,',
      'Canada — M5H 2M9',
      'https://via.placeholder.com/150',
    ),
    PropertyModel(
      '2',
      '123 Main Street,',
      'Vancouver — V6B 1A1',
      'https://via.placeholder.com/150',
    ),
    PropertyModel(
      '3',
      '456 Queen West,',
      'Toronto — M5V 2A2',
      'https://via.placeholder.com/150',
    ),
  ];

  // 3. User Selection & Search State
  String? _selectedUserId;
  final TextEditingController _searchController = TextEditingController();

  // Mock Data
  final List<UserModel> _allUsers = [
    UserModel('1', 'John D', 'https://i.pravatar.cc/150?u=1'),
    UserModel('2', 'Alice R', 'https://i.pravatar.cc/150?u=2'),
    UserModel('3', 'Amelia', 'https://i.pravatar.cc/150?u=3'),
    UserModel('4', 'Robert', 'https://i.pravatar.cc/150?u=4'),
  ];

  List<UserModel> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _filteredUsers = _allUsers; // Initial state: show all
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers =
          _allUsers.where((user) {
            return user.name.toLowerCase().contains(query);
          }).toList();
    });
  }

  // --- VALIDATION HELPER ---
  bool get _isFormValid =>
      _selectedCoreIssue != null &&
      _selectedPropertyId != null &&
      _selectedUserId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'Dispute case'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                      children: [
                        const TextSpan(text: 'Lodge legal '),
                        TextSpan(
                          text: 'dispute',
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                        const TextSpan(text: ' case'),
                      ],
                    ),
                  ),
                  30.verticalSpace,

                  // 2. Dropdown Section
                  _buildLabel('What is the core issue?', isRequired: true),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.backButtonBorderColor,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonFormField2<String>(
                      isExpanded: true,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                      hint: Text(
                        '-- Select --',
                        style: AppTextStyleSU.regular18(
                          AppColors.buttonDisabledColor,
                        ),
                      ),
                      value: _selectedCoreIssue,
                      items:
                          _issueOptions
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      validator: (value) {
                        if (value == null) {
                          return 'Please select feature.';
                        }
                        return null;
                      },
                      onChanged:
                          (val) => setState(() => _selectedCoreIssue = val),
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
                  const SizedBox(height: 24),

                  // 3. Property Slider Section
                  _buildLabel(
                    'Which property is this dispute related to?',
                    isRequired: true,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80, // Height for property card
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _properties.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final prop = _properties[index];
                        final isSelected = _selectedPropertyId == prop.id;
                        return GestureDetector(
                          onTap:
                              () =>
                                  setState(() => _selectedPropertyId = prop.id),
                          child: Container(
                            width: 260,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.backButtonBorderColor,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Property Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    color:
                                        Colors
                                            .grey
                                            .shade200, // Placeholder color
                                    child: Image.network(
                                      prop.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (c, o, s) => const Icon(
                                            Icons.home,
                                            color: Colors.grey,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Address Text
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        prop.address,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        prop.city,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 4. User Search & Slider Section
                  _buildLabel('Who is the dispute against?', isRequired: true),
                  const SizedBox(height: 8),

                  // Search Field
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: AppTextStyleSU.regular16(
                        AppColors.subTextColor2,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.subTextColor2,
                      ),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: AppColors.subTextColor2,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  FocusScope.of(context).unfocus();
                                },
                              )
                              : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.backButtonBorderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Conditional UI: List OR "No User Found"
                  if (_filteredUsers.isEmpty) ...[
                    // NO USER FOUND STATE (From Image 3)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.person_off_outlined,
                              size: 48,
                              color: AppColors.subTextColor2.withOpacity(0.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No user found',
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // HORIZONTAL USER LIST (From Image 4)
                    SizedBox(
                      height: 50,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filteredUsers.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          final isSelected = _selectedUserId == user.id;
                          return GestureDetector(
                            onTap:
                                () => setState(() => _selectedUserId = user.id),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  16.r,
                                ), // Pill shape
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.backButtonBorderColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18.r,
                                    backgroundImage: NetworkImage(
                                      user.avatarUrl,
                                    ),
                                    backgroundColor: Colors.grey.shade200,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    user.name,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 5. Bottom Button
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: AppCommonButtonContainer(
              text: "Continue",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DisputeTimelineScreen(),
                  ),
                );
              },
              // _isFormValid
              //         ? () {
              //             Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (context) => const LodgeDisputeDetailsScreen(),
              //   ),
              // );
              //           // Navigate to next screen
              //           print(
              //             "Continuing with: $_selectedCoreIssue, Prop: $_selectedPropertyId, User: $_selectedUserId",
              //           );
              //         }
              //         : null,
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ],
      ),
    );
  }

  // Helper for labeled inputs with red asterisk
  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        children: [
          TextSpan(text: text),
          if (isRequired)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red, fontSize: 20),
            ),
        ],
      ),
    );
  }
}
