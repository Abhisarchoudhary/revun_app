import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/invite_to_tour/invite_chat_view.dart';
import 'package:rypm_app/app_pages/invite_to_tour/widgets/contact_list_item.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class ChooseFromContactsView extends StatefulWidget {
  const ChooseFromContactsView({super.key});

  @override
  State<ChooseFromContactsView> createState() => _ChooseFromContactsViewState();
}

class _ChooseFromContactsViewState extends State<ChooseFromContactsView> {
  final _searchController = TextEditingController();
  final Set<String> _selectedContacts = {};

  // Mock contact data - will be replaced with API/contacts integration
  final Map<String, List<Map<String, String>>> _contacts = {
    'Recent': [
      {'name': 'Amelia W', 'image': ImagePath.person6},
      {'name': 'Bella F', 'image': ImagePath.dummyperson},
    ],
    'Favorites': [
      {'name': 'Amelia W', 'image': ImagePath.person6},
      {'name': 'Bella F', 'image': ImagePath.dummyperson},
    ],
    'A': [
      {'name': 'Aiden O', 'image': ImagePath.person3},
      {'name': 'Amelia W', 'image': ImagePath.person6},
      {'name': 'Asher S', 'image': ImagePath.person4},
    ],
    'B': [
      {'name': 'Benny T', 'image': ImagePath.person5},
      {'name': 'Bella F', 'image': ImagePath.dummyperson},
    ],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleContact(String name) {
    setState(() {
      if (_selectedContacts.contains(name)) {
        _selectedContacts.remove(name);
      } else {
        _selectedContacts.add(name);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_selectedContacts.isNotEmpty) _buildSelectedNames(),
            Expanded(child: _buildContactList()),
            if (_selectedContacts.isNotEmpty) _buildSendButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: SvgPicture.string(
                _backArrowSvg,
                height: 24.h,
                width: 24.w,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                children: [
                  SvgPicture.string(_searchSvg, height: 16.h, width: 16.w),
                  8.horizontalSpace,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.textSecondary,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedNames() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Text(
        _selectedContacts.join(', '),
        style: AppTextStyleSU.regular16(AppColors.primaryText),
      ),
    );
  }

  Widget _buildContactList() {
    return ListView(
      children:
          _contacts.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ContactSectionHeader(title: entry.key),
                ...entry.value.map((contact) {
                  final name = contact['name']!;
                  return ContactListItem(
                    name: name,
                    imageAsset: contact['image'],
                    showCheckbox: true,
                    isSelected: _selectedContacts.contains(name),
                    onTap: () => _toggleContact(name),
                  );
                }),
              ],
            );
          }).toList(),
    );
  }

  Widget _buildSendButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: AppCommonButton(
          text: 'Send Invite',
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => InviteChatView(userName: _selectedContacts.first),
              ),
            );
          },
          width: double.infinity,
          height: 50.h,
        ),
      ),
    );
  }

  static const _backArrowSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 19l-7-7 7-7" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const _searchSvg =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="7" cy="7" r="5.25" stroke="#6E7787" stroke-width="1.5"/>
<path d="M14 14l-3-3" stroke="#6E7787" stroke-width="1.5" stroke-linecap="round"/>
</svg>''';
}
