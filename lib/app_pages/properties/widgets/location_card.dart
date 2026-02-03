import 'package:flutter/material.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class LocationCard extends StatelessWidget {
  final String name;
  final String address;
  final String distance;

  const LocationCard({super.key, 
    required this.name,
    required this.address,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFFC9D7E5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        title: Text(
          name,style: AppTextStyleSU.bold14(Colors.black),
        ),
        subtitle: Text(address, ),//color: Color(0xff6388A5)
        trailing: Row(
          mainAxisSize:
              MainAxisSize.min, // Ensures the Row takes up minimal space
          children: [
            (Icon(Icons.location_pin, size: 20, color: Color(0xff6388A5))),
            SizedBox(width: 8), // Adds spacing between text and icon
            Text("Distance: $distance"),
          ],
        ),
      ),
    );
  }
}
