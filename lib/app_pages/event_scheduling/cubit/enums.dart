part of 'event_scheduling_state.dart';

enum ConsultationType {
  financing(
    title: "Financing",
    iconPath: ImagePath.consultationFinancingIcon,
    imagePath: ImagePath.consultationFinancingImage,
  ),
  insurance(
    title: "Insurance",
    iconPath: ImagePath.consultationInsuranceIcon,
    imagePath: ImagePath.consultationInsuranceImage,
  ),
  legal(
    title: "Legal",
    iconPath: ImagePath.consultationLegalIcon,
    imagePath: ImagePath.consultationLegalImage,
  ),
  management(
    title: "Management",
    iconPath: ImagePath.consultationManagementIcon,
    imagePath: ImagePath.consultationManagementImage,
  ),
  rentalGuarantee(
    title: "Rental Guarantee",
    iconPath: ImagePath.consultationRentalGuaranteeIcon,
    imagePath: ImagePath.consultationRentalGuaranteeImage,
  ),
  tenantPlacement(
    title: "Tenant Placement",
    iconPath: ImagePath.consultationTenantPlacementIcon,
    imagePath: ImagePath.consultationTenantPlacementImage,
  );

  final String title;
  final String iconPath;
  final String imagePath;

  const ConsultationType({
    required this.title,
    required this.iconPath,
    required this.imagePath,
  });
}

enum MeetType {
  inPerson(
    title: "In Person Consultation",
    imagePath: ImagePath.newInPersonImage,
  ),
  virtual(title: "Virtual Consultation", imagePath: ImagePath.newVirtualImage);

  final String title;
  final String imagePath;

  const MeetType({required this.title, required this.imagePath});
}

enum InPersonEventLocationType {
  rypmOffice(title: "Revun Office", imagePath: ImagePath.rypmOffice),
  yourLocation(title: "Your Location", imagePath: ImagePath.yourLocation);

  final String title;
  final String imagePath;

  const InPersonEventLocationType({
    required this.title,
    required this.imagePath,
  });
}
