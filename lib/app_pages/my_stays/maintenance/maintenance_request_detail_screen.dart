import 'dart:io';
import 'package:flutter/material.dart';

class MaintenanceRequestDetailScreen extends StatelessWidget {
  final String description;
  final List<File> images;
  const MaintenanceRequestDetailScreen({super.key, required this.description, required this.images});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Request Detail — coming soon")));
}
