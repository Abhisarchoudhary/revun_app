import 'package:flutter/material.dart';

class CommonBackButton extends StatelessWidget {
  const CommonBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 40,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        boxShadow: [
          // BoxShadow(
          //   color: const Color(0x40000000), // #00000040
          //   blurRadius: 4,
          //   offset: const Offset(0, 0),
          // ),
          // BoxShadow(
          //   color: const Color(0x40000000), // #00000040
          //   blurRadius: 4,
          //   offset: const Offset(0, 0),
          //   blurStyle: BlurStyle.inner,
          // ),
          BoxShadow(
            color: Colors.black
                .withOpacity(0.25), // Equivalent to #00000040 (opacity 40%)
            offset: Offset(2, 0), // No offset
            blurRadius: 4, // Blur radius
            spreadRadius: 0, // No spread
          ),
        ],
        shape: BoxShape.circle,
        color: Theme.of(context).primaryColor,
      ),
      child: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
