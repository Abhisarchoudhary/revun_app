// Function to extract text content from HTML
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

String extractStringFromHTML(String htmlString) {
  // Remove HTML tags and attributes
  String withoutTags = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');

  // Remove leading and trailing whitespace
  String trimmedString = withoutTags.trim();

  return trimmedString;
}

void launchUrl(String url) async {
  print("url launch ==> $url");
  try {
    if (await canLaunchUrl(Uri.parse(url))) {
      final launched = await launchUrlString(url, mode: LaunchMode.inAppBrowserView);
      // final launched = await launch(url);
      // if (!launched) {
      //   ShowAppMessage.showToast("Could not launch $url", type: ToastType.error);
      // }
    } else {
      ShowAppMessage.showToast("URL not launch able", type: ToastType.error);
    }
  } catch (e) {
    print('Launch error: $e');
    ShowAppMessage.showToast("Launch error: $e", type: ToastType.error);
  }

  // if (await canLaunchUrl(Uri.parse(url))) {
  //   await launchUrlString(url,mode: LaunchMode.inAppBrowserView);
  // } else {
  //   ShowAppMessage.showToast("Could not launch $url");
  //   throw 'Could not launch $url';
  // }
}

Future<void> openGoogleMapsDirections(String destinationAddress) async {
  final encodedAddress = Uri.encodeComponent(destinationAddress); // Encode address for URL safety

  final googleMapsAppUri = "google.navigation:q=$encodedAddress&mode=d"; // Driving mode
  final googleMapsWebUri = "https://www.google.com/maps/dir/?api=1&destination=$encodedAddress&travelmode=driving"; // Web fallback

  if (await canLaunchUrl(Uri.parse("google.maps://"))) {
    print("destinationAddress ==> ${googleMapsAppUri}");
    await launchUrlString(googleMapsAppUri);
  } else {
    print("destinationAddress ==> ${googleMapsWebUri}");
    await launchUrlString(googleMapsWebUri, mode: LaunchMode.externalApplication);
  }
}

void openUber({required String destLat, required String destLng}) async {
  final uberAppUrl =
      "uber://?action=setPickup&dropoff[latitude]=$destLat&dropoff[longitude]=$destLng";
  final uberWebUrl =
      "https://m.uber.com/ul/?action=setPickup&dropoff[latitude]=$destLat&dropoff[longitude]=$destLng";

  if (await canLaunchUrl(Uri.parse(uberAppUrl))) {
    await launchUrlString(uberAppUrl);
  } else {
    await launchUrlString(uberWebUrl, mode: LaunchMode.externalApplication);
  }
}

void callOnNumber(String number) async {
  final Uri launchUri = Uri(
    scheme: 'tel',
    path: number.replaceAll(" ", ""),
  );
  await launchUrlString(launchUri.toString());
}

String removeTrailingZeros(dynamic input) {
  double? value;
  // Try to parse input to double
  if (input is String) {
    value = double.tryParse(input);
  } else if (input is double || input is int) {
    value = input.toDouble();
  }

  if (value == null) return input.toString(); // Return original if not a valid number

  // Convert and remove trailing zeros
  return value.toStringAsFixed(10).replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatRemainingTime(DateTime target) {
  final diff = target.difference(DateTime.now());
  print("diff ==> ${diff}");
  if (diff.isNegative) {
    return "0hr 0min"; // event already passed
  }

  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;

  return "${hours}hr ${minutes}min";
}


