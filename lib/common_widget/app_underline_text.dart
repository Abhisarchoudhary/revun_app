import 'package:flutter/material.dart';

class AppUnderlinedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color underlineColor;
  final double underlineThickness;
  final double underlineSpacing;

  const AppUnderlinedText({
    Key? key,
    required this.text,
    required this.style,
    required this.underlineColor,
    this.underlineThickness = 0.5,
    this.underlineSpacing = 1.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: underlineColor,
            width: underlineThickness,
          ),
        ),
      ),
      padding: EdgeInsets.only(bottom: underlineSpacing),
      child: Text(
        text,
        style: style.copyWith(decoration: TextDecoration.none),
      ),
    );
  }
}
