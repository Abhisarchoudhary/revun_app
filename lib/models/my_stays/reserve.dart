import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart' as tt;

/// A single reservation (offer to lease) returned by
/// `GET /my-stays/reserves?tenant_id=<id>`.
///
/// Every field is nullable on purpose: the backend currently returns `null`
/// for several columns and may start populating them later, so parsing must
/// never assume a value is present.
class Reserve {
  final String? id;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? agentId;
  final String? status;
  final num? monthlyRent;
  final DateTime? moveInDate;
  final num? additionalMonthlyRent;
  final String? additionalNotes;
  final String? contingencies;
  final int? noOfOccupants;
  final bool? termsAndConditions;
  final String? howYouAddOccupants;
  final bool? offerCancellationPolicy;
  final num? depositAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ReserveProperty? property;

  const Reserve({
    this.id,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.agentId,
    this.status,
    this.monthlyRent,
    this.moveInDate,
    this.additionalMonthlyRent,
    this.additionalNotes,
    this.contingencies,
    this.noOfOccupants,
    this.termsAndConditions,
    this.howYouAddOccupants,
    this.offerCancellationPolicy,
    this.depositAmount,
    this.createdAt,
    this.updatedAt,
    this.property,
  });

  factory Reserve.fromJson(Map<String, dynamic> json) => Reserve(
        id: json['id']?.toString(),
        tenantId: json['tenant_id']?.toString(),
        propertyId: json['property_id']?.toString(),
        ownerId: json['owner_id']?.toString(),
        // The leasing agent assigned to this reserve. The property owner
        // (`owner_id`) is NOT the agent, so we only read agent-specific fields.
        agentId: json['agent_id']?.toString() ??
            json['leasing_agent_id']?.toString() ??
            (json['agent'] is Map<String, dynamic>
                ? json['agent']['id']?.toString()
                : null) ??
            (json['property'] is Map<String, dynamic>
                ? (json['property']['agent_id']?.toString() ??
                    json['property']['leasing_agent_id']?.toString())
                : null),
        status: json['status']?.toString(),
        monthlyRent: json['monthly_rent'] as num?,
        moveInDate: _parseDate(json['move_in_date']),
        additionalMonthlyRent: json['additional_monthly_rent'] as num?,
        additionalNotes: json['additional_notes']?.toString(),
        contingencies: json['contingencies']?.toString(),
        noOfOccupants: (json['no_of_occupants'] as num?)?.toInt(),
        termsAndConditions: json['terms_and_conditions'] as bool?,
        howYouAddOccupants: json['how_you_add_occupants']?.toString(),
        offerCancellationPolicy: json['offer_cancellation_policy'] as bool?,
        depositAmount: json['deposit_amount'] as num?,
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
        property: json['property'] is Map<String, dynamic>
            ? ReserveProperty.fromJson(json['property'])
            : null,
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  /// Maps the raw backend status (e.g. `PENDING`) to the UI-facing label used
  /// across the offers screens (e.g. `Pending`). Falls back to the raw status
  /// (title-cased) when an unknown value arrives.
  String get displayStatus {
    switch (status?.toUpperCase()) {
      case 'PENDING':
        return OfferStatus.pending.getFormattedStatus();
      case 'APPROVED':
        return OfferStatus.approved.getFormattedStatus();
      case 'DECLINED':
      case 'REJECTED':
        return OfferStatus.declined.getFormattedStatus();
      case 'COUNTER_OFFER':
      case 'COUNTER-OFFER':
        return OfferStatus.counterOffer.getFormattedStatus();
      case 'ACTIVE':
        return OfferStatus.active.getFormattedStatus();
      case 'NOTICE_GIVEN':
        return OfferStatus.noticeGiven.getFormattedStatus();
      case 'COUNTER_NOTICE_GIVEN':
        return OfferStatus.counterNoticeGiven.getFormattedStatus();
      default:
        final raw = status;
        if (raw == null || raw.isEmpty) return '';
        return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
  }

  /// Adapts this reservation to the [Offer] model the offers UI already
  /// consumes, so the existing list item + detail screen can render it.
  Offer toOffer() => Offer(
        id: id,
        propertyId: propertyId,
        tenantId: tenantId,
        agentId: agentId,
        moveInDate: moveInDate,
        offerAmount: monthlyRent?.toInt(),
        status: displayStatus,
        createdAt: createdAt,
        updatedAt: updatedAt,
        expiresIn: '',
        property: tt.Property(
          id: property?.id,
          name: property?.address,
          address: property?.address,
          city: property?.city,
          thumbnailImage: property?.thumbnailUrl,
          latitude: property?.latitude,
          longitude: property?.longitude,
          bedrooms: property?.bedrooms,
          bathrooms: property?.bathrooms,
        ),
      );
}

/// The property attached to a [Reserve]. Mirrors the (large) `property` object
/// from the reserves response. Only the fields the app needs today are mapped;
/// all are nullable since the payload is sparsely populated.
class ReserveProperty {
  final String? id;
  final String? ownerId;
  final String? address;
  final String? streetAddress;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String? latitude;
  final String? longitude;
  final String? propertyType;
  final String? houseType;
  final String? bedrooms;
  final num? bathrooms;
  final num? price;
  final String? currency;
  final String? thumbnailUrl;
  final String? description;
  final int? squareFeet;

  const ReserveProperty({
    this.id,
    this.ownerId,
    this.address,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
    this.propertyType,
    this.houseType,
    this.bedrooms,
    this.bathrooms,
    this.price,
    this.currency,
    this.thumbnailUrl,
    this.description,
    this.squareFeet,
  });

  factory ReserveProperty.fromJson(Map<String, dynamic> json) => ReserveProperty(
        id: json['id']?.toString(),
        ownerId: json['owner_id']?.toString(),
        address: json['address']?.toString(),
        streetAddress: json['street_address']?.toString(),
        city: json['city']?.toString(),
        province: json['province']?.toString(),
        postalCode: json['postal_code']?.toString(),
        country: json['country']?.toString(),
        latitude: json['latitude']?.toString(),
        longitude: json['longitude']?.toString(),
        propertyType: json['property_type']?.toString(),
        houseType: json['house_type']?.toString(),
        bedrooms: json['bedrooms']?.toString(),
        bathrooms: json['bathrooms'] as num?,
        price: json['price'] as num?,
        currency: json['currency']?.toString(),
        thumbnailUrl: json['thumbnail_url']?.toString(),
        description: json['description']?.toString(),
        squareFeet: (json['square_feet'] as num?)?.toInt(),
      );
}
