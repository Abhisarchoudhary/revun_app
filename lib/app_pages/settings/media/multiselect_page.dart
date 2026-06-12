

import 'package:flutter/material.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class MobileDataScreen extends StatefulWidget {
  const MobileDataScreen({super.key});

  @override
  State<MobileDataScreen> createState() => _MobileDataScreenState();
}

class _MobileDataScreenState extends State<MobileDataScreen> {
  // Define the available options
  final List<String> _options = [
    'Photos',
    'Audio',
    'Videos',
    'Documents',
  ];

  // Store selected items (initially all selected based on your image)
  final List<String> _selectedItems = [
    'Photos',
    'Audio',
    'Videos',
    'Documents',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AppColors.primaryColor,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).mediaMobileDataTitle,
          style: AppTextStyleSU.regular18(AppColors.primaryColor),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
        itemCount: _options.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index) {
          final option = _options[index];
          final isSelected = _selectedItems.contains(option);

          return InkWell(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedItems.remove(option);
                } else {
                  _selectedItems.add(option);
                }
              });
              // TODO: Call API or save preference here
              print("Selected items: $_selectedItems");
            },
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Option Title
                Text(
                  option,
                  style: AppTextStyleSU.regular16(AppColors.primaryColor),
                ),
                
                // Custom Checkbox
                SizedBox(
                  height: 24,
                  width: 24,
                  child: Checkbox(
                    value: isSelected,
                    activeColor: AppColors.primaryColor,
                    checkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4), // Square with slight radius
                    ),
                    side: const BorderSide(
                      color: AppColors.primaryColor, 
                      width: 1.5,
                    ),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedItems.add(option);
                        } else {
                          _selectedItems.remove(option);
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}