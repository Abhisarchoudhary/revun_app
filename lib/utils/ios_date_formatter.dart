import 'package:intl/intl.dart';

String formatIsoDate(String? isoString) {
  if (isoString == null || isoString.isEmpty) return '';

  try {
    // 1. Parse the ISO string
    DateTime dateTime = DateTime.parse(isoString).toLocal();

    // 2. Format: "02:18 PM 21/02/2025"
    return DateFormat('hh:mm a dd/MM/yyyy').format(dateTime);
  } catch (e) {
    // Fallback if parsing fails (optional)
    return isoString; 
  }
}