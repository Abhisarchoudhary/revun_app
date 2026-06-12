import 'package:flutter/material.dart';
import 'package:country_picker/country_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class CustomPhoneField extends StatefulWidget {
  const CustomPhoneField({super.key});

  @override
  State<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

class _CustomPhoneFieldState extends State<CustomPhoneField> {
  Country _selectedCountry = Country.parse('CA'); // default country (India)
  TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return

      Row(
      children: [
        // Circular flag + dial code
        GestureDetector(
          onTap: () {
            showCountryPicker(
              context: context,
              showPhoneCode: true,
              onSelect: (Country country) {
                setState(() {
                  _selectedCountry = country;
                });
              },
            );
          },
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/flags/${_selectedCountry.countryCode.toLowerCase()}.png',
                  package: 'country_picker',
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+${_selectedCountry.phoneCode}',
                style: const TextStyle(fontSize: 16),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).commonPhoneNumber,
            ),
          ),
        ),
      ],
    );
  }
}
