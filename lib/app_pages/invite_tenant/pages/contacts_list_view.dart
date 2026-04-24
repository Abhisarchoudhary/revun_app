import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class _ContactItem {
  final String name;
  final String? imagePath;

  const _ContactItem({required this.name, this.imagePath});
}

class ContactsListView extends StatefulWidget {
  const ContactsListView({super.key});

  @override
  State<ContactsListView> createState() => _ContactsListViewState();
}

class _ContactsListViewState extends State<ContactsListView> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedName;
  String _searchQuery = '';

  // Mock contacts data — replace with flutter_contacts when plugin is added
  final List<_ContactItem> _allContacts = const [
    _ContactItem(name: "Aiden O"),
    _ContactItem(name: "Amelia W"),
    _ContactItem(name: "Asher S"),
    _ContactItem(name: "Bella F"),
    _ContactItem(name: "Benny T"),
    _ContactItem(name: "Clara M"),
    _ContactItem(name: "David R"),
    _ContactItem(name: "Emma L"),
  ];

  final List<String> _recentNames = const ["Amelia W", "Bella F"];
  final List<String> _favoriteNames = const ["Amelia W", "Bella F"];

  List<_ContactItem> get _filteredContacts {
    if (_searchQuery.isEmpty) return _allContacts;
    return _allContacts
        .where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Map<String, List<_ContactItem>> get _groupedContacts {
    final map = <String, List<_ContactItem>>{};
    for (final c in _filteredContacts) {
      final letter = c.name[0].toUpperCase();
      map.putIfAbsent(letter, () => []).add(c);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Contacts"),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
                prefixIcon: Icon(Icons.search, color: AppColors.lightText),
                filled: true,
                fillColor: AppColors.fieldBorderColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),

          // Selected name display
          if (_selectedName != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _selectedName!,
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
              ),
            ),

          // Contacts list
          Expanded(
            child: ListView(
              children: [
                if (_searchQuery.isEmpty) ...[
                  _buildSection("Recent", _recentNames),
                  _buildSection("Favourites", _favoriteNames),
                ],
                ..._groupedContacts.entries.map(
                  (entry) => _buildLetterSection(entry.key, entry.value),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          _selectedName != null
              ? Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                child: AppCommonButton(
                  text: "Continue",
                  backgroundColor: AppColors.newPrimaryColor,
                  onPressed: () async {
                    final result = await NavigationService.navigateTo(
                      AppRoutes.userInformationView,
                      arguments: {"userName": _selectedName},
                    );
                    if (result is Map<String, dynamic> && mounted) {
                      Navigator.pop(context, result);
                    }
                  },
                ),
              )
              : null,
    );
  }

  Widget _buildSection(String title, List<String> names) {
    final contacts = _allContacts.where((c) => names.contains(c.name)).toList();
    if (contacts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Text(
            title,
            style: AppTextStyleSU.semiBold14(AppColors.lightText),
          ),
        ),
        ...contacts.map((c) => _buildContactTile(c)),
      ],
    );
  }

  Widget _buildLetterSection(String letter, List<_ContactItem> contacts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Text(
            letter,
            style: AppTextStyleSU.semiBold14(AppColors.lightText),
          ),
        ),
        ...contacts.map((c) => _buildContactTile(c)),
      ],
    );
  }

  Widget _buildContactTile(_ContactItem contact) {
    final isSelected = _selectedName == contact.name;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedName = isSelected ? null : contact.name;
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: AppColors.fieldBorderColor,
              backgroundImage:
                  contact.imagePath != null
                      ? AssetImage(contact.imagePath!)
                      : null,
              child:
                  contact.imagePath == null
                      ? Text(
                        contact.name[0],
                        style: AppTextStyleSU.semiBold16(
                          AppColors.subTextColor,
                        ),
                      )
                      : null,
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                contact.name,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.newPrimaryColor,
                size: 24.sp,
              ),
          ],
        ),
      ),
    );
  }
}
