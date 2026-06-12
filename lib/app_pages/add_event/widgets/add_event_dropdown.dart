part of '../add_event_view.dart';

class AddEventDropDown extends StatelessWidget {
  final void Function(String) onChanged;
  final List<String> options;
  final String? selectedValue;
  final String? hintText;
  const AddEventDropDown({
    super.key,
    required this.onChanged,
    required this.options,
    this.selectedValue,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return CommonDropdown(
      onChanged: onChanged,
      options: options,
      selectedValue: selectedValue,
      hintText: hintText ?? AppLocalizations.of(context).addEventSelect,
      height: 40.h,
      spacer: true,
      itemBuilder: (value, isSelected) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            value,
            style: AppTextStyleSU.semiBold14(
              isSelected ? AppColors.textWhiteColor : AppColors.primaryText,
            ),
          ),
        );
      },
    );
  }
}
