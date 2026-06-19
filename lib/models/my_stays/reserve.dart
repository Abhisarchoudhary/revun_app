import 'package:revun/models/lease/lease_document.dart';
import 'package:revun/models/lease/lease_model.dart';
import 'package:revun/models/my_stays/early_access_request.dart';
import 'package:revun/models/my_stays/key_access.dart';
import 'package:revun/models/my_stays/key_work_order.dart';
import 'package:revun/models/my_stays/leave_notice.dart';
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
  final String? leaseId;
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
  final DateTime? offerDeadline;
  final num? depositAmount;
  final num? counterOfferAmount;
  final DateTime? counterOfferedAt;
  final DateTime? counterOfferExpiresAt;
  final String? counterOfferedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ReserveProperty? property;
  final LeaseModel? lease;
  final List<ReserveCounterOffer> counterOffers;

  /// Documents attached to this stay, embedded in the `/my-stays/reserves`
  /// response (`document_type`, file url, etc.). Lets the documents UI render
  /// without a separate `GET /my-stays/documents` call.
  final List<LeaseDocument> documents;

  /// Per-stay key access record (lockbox code, retrieved keys, media, etc.),
  /// embedded in the `/my-stays/reserves` response so the Keys Access screen
  /// renders without a separate `GET /my-stays/key-access` call.
  final KeyAccess? keyAccess;

  /// Keys early-access requests (move-in before lease start) for this stay.
  final List<EarlyAccessRequest> earlyAccessRequests;

  /// Key work orders (order extra keys / report issue) for this stay.
  final List<KeyWorkOrder> keyWorkOrders;

  /// Leave (move-out) notices attached to this stay, embedded in the
  /// `/my-stays/reserves` response (with their `counters` negotiation history).
  /// Lets the Current Stay screen render the notice card / status without a
  /// separate `GET /my-stays/leave-notices` call.
  final List<LeaveNotice> leaveNotices;

  const Reserve({
    this.id,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.agentId,
    this.leaseId,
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
    this.offerDeadline,
    this.depositAmount,
    this.counterOfferAmount,
    this.counterOfferedAt,
    this.counterOfferExpiresAt,
    this.counterOfferedBy,
    this.createdAt,
    this.updatedAt,
    this.property,
    this.lease,
    this.counterOffers = const [],
    this.documents = const [],
    this.keyAccess,
    this.earlyAccessRequests = const [],
    this.keyWorkOrders = const [],
    this.leaveNotices = const [],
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
        leaseId: json['lease_id']?.toString(),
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
        offerDeadline: _parseDate(json['offer_deadline']),
        depositAmount: json['deposit_amount'] as num?,
        counterOfferAmount: _parseNum(json['counter_offer_amount']),
        counterOfferedAt: _parseDate(json['counter_offered_at']),
        counterOfferExpiresAt: _parseDate(json['counter_offer_expires_at']),
        counterOfferedBy: json['counter_offered_by']?.toString(),
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
        property: json['property'] is Map<String, dynamic>
            ? ReserveProperty.fromJson(json['property'])
            : null,
        lease: json['lease'] is Map<String, dynamic>
            ? LeaseModel.fromJson(json['lease'] as Map<String, dynamic>)
            : null,
        counterOffers: json['counter_offers'] is List
            ? (json['counter_offers'] as List)
                .whereType<Map<String, dynamic>>()
                .map(ReserveCounterOffer.fromJson)
                .toList()
            : const [],
        documents: json['documents'] is List
            ? (json['documents'] as List)
                .whereType<Map<String, dynamic>>()
                .map(LeaseDocument.fromJson)
                .toList()
            : const [],
        keyAccess: json['key_access'] is Map<String, dynamic>
            ? KeyAccess.fromJson(json['key_access'] as Map<String, dynamic>)
            : null,
        earlyAccessRequests: json['early_access_requests'] is List
            ? (json['early_access_requests'] as List)
                .whereType<Map<String, dynamic>>()
                .map(EarlyAccessRequest.fromJson)
                .toList()
            : const [],
        keyWorkOrders: json['key_work_orders'] is List
            ? (json['key_work_orders'] as List)
                .whereType<Map<String, dynamic>>()
                .map(KeyWorkOrder.fromJson)
                .toList()
            : const [],
        leaveNotices: json['leave_notices'] is List
            ? (json['leave_notices'] as List)
                .whereType<Map<String, dynamic>>()
                .map(LeaveNotice.fromJson)
                .toList()
            : const [],
      );

  static num? _parseNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  /// The most recent entry in [counterOffers] (by `created_at`), or `null`
  /// when no counter offer has been made yet.
  ReserveCounterOffer? get latestCounterOffer {
    if (counterOffers.isEmpty) return null;
    return counterOffers.reduce((a, b) {
      if (a.createdAt == null) return b;
      if (b.createdAt == null) return a;
      return a.createdAt!.isAfter(b.createdAt!) ? a : b;
    });
  }

  /// Whether a counter offer was *received* from the owner/agent — i.e. the
  /// most recent counter (reserve-level fields first, then the latest entry in
  /// [counterOffers]) was made by someone OTHER than this stay's tenant.
  ///
  /// The tenant's own counter offers do NOT count: when the latest counter is
  /// the tenant's, the reserve stays in its normal (pending) flow. Only an
  /// owner/agent counter flips the UI into the "Counter-Offer Received" state.
  bool get hasReceivedCounterOffer {
    final topLevelBy = counterOfferedBy;
    if (counterOfferAmount != null &&
        topLevelBy != null &&
        topLevelBy.isNotEmpty &&
        topLevelBy != tenantId) {
      return true;
    }
    final latest = latestCounterOffer;
    final by = latest?.offeredBy;
    return by != null && by.isNotEmpty && by != tenantId;
  }

  /// The amount of the counter offer received from the owner/agent, preferring
  /// the reserve-level [counterOfferAmount] and falling back to the latest
  /// entry in [counterOffers]. `null` when no owner counter has been received.
  num? get receivedCounterAmount {
    if (!hasReceivedCounterOffer) return null;
    return counterOfferAmount ?? latestCounterOffer?.amount;
  }

  /// Maps the raw backend status (e.g. `PENDING`) to the UI-facing label used
  /// across the offers screens (e.g. `Pending`). Falls back to the raw status
  /// (title-cased) when an unknown value arrives.
  String get displayStatus {
    final s = status?.toUpperCase();
    // A counter offer received from the owner/agent supersedes the raw status
    // while the offer is still under negotiation: the backend keeps reporting
    // PENDING, but the tenant needs to see the "Counter-Offer Received" UI.
    if (hasReceivedCounterOffer &&
        (s == null ||
            s == 'PENDING' ||
            s == 'COUNTER_OFFER' ||
            s == 'COUNTER-OFFER')) {
      return OfferStatus.counterOffer.getFormattedStatus();
    }
    switch (s) {
      case 'PENDING':
        // Once a pending offer's deadline has elapsed it is automatically
        // treated as Declined everywhere the offer is shown (the offers list
        // card and the offer detail screen), instead of lingering on
        // "Pending · Expires in Expired".
        if (isOfferDeadlinePassed) {
          return OfferStatus.declined.getFormattedStatus();
        }
        return OfferStatus.pending.getFormattedStatus();
      case 'APPROVED':
      case 'ACCEPTED':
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

  /// The effective move-out date for this stay, taken from the attached leave
  /// notices. Uses the latest (furthest-out) `move_out_date` across all leave
  /// notices so the most recently agreed/proposed termination date wins.
  /// `null` when no leave notice carries a parseable date.
  DateTime? get moveOutDate {
    DateTime? latest;
    for (final notice in leaveNotices) {
      final parsed = _parseDate(notice.moveOutDate);
      if (parsed == null) continue;
      if (latest == null || parsed.isAfter(latest)) latest = parsed;
    }
    return latest;
  }

  /// Whether this stay has reached (or passed) its move-out date. Once `true`
  /// the stay leaves the Current Stay tab and shows under Moved Out. The
  /// comparison is date-only, so the stay moves out *on* the move-out date.
  bool get hasMovedOut {
    final out = moveOutDate;
    if (out == null) return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final outDate = DateTime(out.year, out.month, out.day);
    return !todayDate.isBefore(outDate);
  }

  /// Whether this offer's [offerDeadline] has already passed. Used to auto-flip
  /// a pending offer to Declined once it expires (see [displayStatus]).
  bool get isOfferDeadlinePassed {
    final deadline = offerDeadline;
    if (deadline == null) return false;
    return deadline.difference(DateTime.now()).isNegative;
  }

  /// Formats time remaining until [offerDeadline] as "Xh Ym" for pending offers.
  String get _expiresInLabel {
    if (offerDeadline == null) return '';
    final s = status?.toUpperCase();
    if (s != 'PENDING') return '';
    final remaining = offerDeadline!.difference(DateTime.now());
    if (remaining.isNegative) return '';
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }

  /// Adapts this reservation to the [Offer] model the offers UI already
  /// consumes, so the existing list item + detail screen can render it.
  Offer toOffer() => Offer(
        id: id,
        propertyId: propertyId,
        tenantId: tenantId,
        agentId: agentId,
        ownerId: ownerId,
        buildingId: property?.buildingId,
        moveInDate: moveInDate,
        offerAmount: monthlyRent?.toInt(),
        status: displayStatus,
        createdAt: createdAt,
        updatedAt: updatedAt,
        expiresIn: _expiresInLabel,
        offerDeadline: offerDeadline,
        depositAmount: depositAmount,
        counterOfferAmount: receivedCounterAmount,
        additionalMonthlyRent: additionalMonthlyRent,
        additionalNotes: additionalNotes,
        contingencies: contingencies,
        noOfOccupants: noOfOccupants,
        property: tt.Property(
          id: property?.id,
          name: property?.address,
          address: property?.address,
          city: property?.city,
          province: property?.province,
          postalCode: property?.postalCode,
          thumbnailImage: property?.thumbnailUrl,
          latitude: property?.latitude,
          longitude: property?.longitude,
          bedrooms: property?.bedrooms,
          bathrooms: property?.bathrooms,
          kitchen: property?.kitchen,
          squareFeet: property?.squareFeet,
          parkingGarage: property?.parkingGarage,
          lockerStorage: property?.lockerStorage,
          propertyType: property?.propertyType,
          houseType: property?.houseType,
          description: property?.description,
          availableDate: property?.availableDate,
          community: property?.community,
        ),
      );
}

/// A single entry in the `counter_offers` history attached to a [Reserve].
class ReserveCounterOffer {
  final String? id;
  final String? tenantStayId;
  final num? amount;
  final String? offeredBy;
  final DateTime? createdAt;

  const ReserveCounterOffer({
    this.id,
    this.tenantStayId,
    this.amount,
    this.offeredBy,
    this.createdAt,
  });

  factory ReserveCounterOffer.fromJson(Map<String, dynamic> json) =>
      ReserveCounterOffer(
        id: json['id']?.toString(),
        tenantStayId: json['tenant_stay_id']?.toString(),
        amount: Reserve._parseNum(json['amount']),
        offeredBy: json['offered_by']?.toString(),
        createdAt: Reserve._parseDate(json['created_at']),
      );
}

/// The property attached to a [Reserve]. Mirrors the (large) `property` object
/// from the reserves response. Only the fields the app needs today are mapped;
/// all are nullable since the payload is sparsely populated.
class ReserveProperty {
  final String? id;
  final String? ownerId;
  final String? buildingId;
  final String? address;
  final String? streetAddress;
  final String? unitNo;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String? latitude;
  final String? longitude;
  final String? propertyType;
  final String? houseType;
  final String? ownership;
  final String? bedrooms;
  final num? bathrooms;
  final int? kitchen;
  final int? parkingGarage;
  final int? lockerStorage;
  final int? squareFeet;
  final num? price;
  final String? currency;
  final DateTime? availableDate;
  final String? thumbnailUrl;
  final String? description;
  final String? propertyStatus;
  final String? listingType;
  final String? community;
  final String? municipality;
  final String? frontingOn;
  final String? portionForRent;
  final String? style;
  final String? construction;
  final String? crossStreet;
  final String? propertyCondition;
  final String? heatingFuel;
  final String? telephone;
  final String? sewer;
  final String? listedBy;
  final String? dataSource;
  final String? mlsListingId;
  final String? featuredService;
  final String? meetWay;
  final String? utilities;
  final String? companyName;
  final String? corporationNumber;
  final String? taxId;
  final String? companyPhoneNumber;
  final String? companyWebsite;
  final String? companyLocation;
  final String? ownerPresentKey;
  final String? propertyAssessmentSetting;
  final String? tourSetting;
  final String? imageSetting;
  final ReservePropertyKeys? propertyKeysEnhanced;

  const ReserveProperty({
    this.id,
    this.ownerId,
    this.buildingId,
    this.address,
    this.streetAddress,
    this.unitNo,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
    this.propertyType,
    this.houseType,
    this.ownership,
    this.bedrooms,
    this.bathrooms,
    this.kitchen,
    this.parkingGarage,
    this.lockerStorage,
    this.squareFeet,
    this.price,
    this.currency,
    this.availableDate,
    this.thumbnailUrl,
    this.description,
    this.propertyStatus,
    this.listingType,
    this.community,
    this.municipality,
    this.frontingOn,
    this.portionForRent,
    this.style,
    this.construction,
    this.crossStreet,
    this.propertyCondition,
    this.heatingFuel,
    this.telephone,
    this.sewer,
    this.listedBy,
    this.dataSource,
    this.mlsListingId,
    this.featuredService,
    this.meetWay,
    this.utilities,
    this.companyName,
    this.corporationNumber,
    this.taxId,
    this.companyPhoneNumber,
    this.companyWebsite,
    this.companyLocation,
    this.ownerPresentKey,
    this.propertyAssessmentSetting,
    this.tourSetting,
    this.imageSetting,
    this.propertyKeysEnhanced,
  });

  factory ReserveProperty.fromJson(Map<String, dynamic> json) => ReserveProperty(
        id: json['id']?.toString(),
        ownerId: json['owner_id']?.toString(),
        buildingId: json['building_id']?.toString(),
        address: json['address']?.toString(),
        streetAddress: json['street_address']?.toString(),
        unitNo: json['unit_no']?.toString(),
        city: json['city']?.toString(),
        province: json['province']?.toString(),
        postalCode: json['postal_code']?.toString(),
        country: json['country']?.toString(),
        latitude: json['latitude']?.toString(),
        longitude: json['longitude']?.toString(),
        propertyType: json['property_type']?.toString(),
        houseType: json['house_type']?.toString(),
        ownership: json['ownership']?.toString(),
        bedrooms: json['bedrooms']?.toString(),
        bathrooms: json['bathrooms'] as num?,
        kitchen: (json['kitchen'] as num?)?.toInt(),
        parkingGarage: (json['parking_garage'] as num?)?.toInt(),
        lockerStorage: (json['locker_storage'] as num?)?.toInt(),
        squareFeet: (json['square_feet'] as num?)?.toInt(),
        price: json['price'] as num?,
        currency: json['currency']?.toString(),
        availableDate: _parseDate(json['available_date']),
        thumbnailUrl: json['thumbnail_url']?.toString(),
        description: json['description']?.toString(),
        propertyStatus: json['property_status']?.toString(),
        listingType: json['listing_type']?.toString(),
        community: json['community']?.toString(),
        municipality: json['municipality']?.toString(),
        frontingOn: json['fronting_on']?.toString(),
        portionForRent: json['portion_for_rent']?.toString(),
        style: json['style']?.toString(),
        construction: json['construction']?.toString(),
        crossStreet: json['cross_street']?.toString(),
        propertyCondition: json['property_condition']?.toString(),
        heatingFuel: json['heating_fuel']?.toString(),
        telephone: json['telephone']?.toString(),
        sewer: json['sewer']?.toString(),
        listedBy: json['listed_by']?.toString(),
        dataSource: json['data_source']?.toString(),
        mlsListingId: json['mls_listing_id']?.toString(),
        featuredService: json['featured_service']?.toString(),
        meetWay: json['meet_way']?.toString(),
        utilities: json['utilities']?.toString(),
        companyName: json['company_name']?.toString(),
        corporationNumber: json['corporation_number']?.toString(),
        taxId: json['tax_id']?.toString(),
        companyPhoneNumber: json['company_phone_number']?.toString(),
        companyWebsite: json['company_website']?.toString(),
        companyLocation: json['company_location']?.toString(),
        ownerPresentKey: json['owner_present_key']?.toString(),
        propertyAssessmentSetting: json['property_assessment_setting']?.toString(),
        tourSetting: json['tour_setting']?.toString(),
        imageSetting: json['image_setting']?.toString(),
        propertyKeysEnhanced: json['property_keys_enhanced'] is Map<String, dynamic>
            ? ReservePropertyKeys.fromJson(
                json['property_keys_enhanced'] as Map<String, dynamic>)
            : null,
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}

/// The `property_keys_enhanced` object attached to a [ReserveProperty]. Holds
/// the key access configuration (lockbox code, key inventory) shown on the
/// Keys Access screen after the reserve is approved and paid.
class ReservePropertyKeys {
  final String? id;
  final String? keyAccessType;
  final bool? lockboxProvided;
  final String? lockboxCode;
  final String? lockboxPhotoUrl;
  final String? lockboxZoomedPhotoUrl;
  final int? totalKeySets;
  final String? keysPhotoUrl;

  /// Key name (e.g. `front_door`) -> quantity, from `keys_data`.
  final Map<String, int> keysData;

  const ReservePropertyKeys({
    this.id,
    this.keyAccessType,
    this.lockboxProvided,
    this.lockboxCode,
    this.lockboxPhotoUrl,
    this.lockboxZoomedPhotoUrl,
    this.totalKeySets,
    this.keysPhotoUrl,
    this.keysData = const {},
  });

  /// Total number of keys across all entries in [keysData].
  int get totalKeysCount =>
      keysData.values.fold(0, (sum, quantity) => sum + quantity);

  factory ReservePropertyKeys.fromJson(Map<String, dynamic> json) {
    final keysData = <String, int>{};
    if (json['keys_data'] is Map<String, dynamic>) {
      (json['keys_data'] as Map<String, dynamic>).forEach((key, value) {
        if (value is Map<String, dynamic>) {
          keysData[key] = (value['quantity'] as num?)?.toInt() ?? 0;
        }
      });
    }
    return ReservePropertyKeys(
      id: json['id']?.toString(),
      keyAccessType: json['key_access_type']?.toString(),
      lockboxProvided: json['lockbox_provided'] as bool?,
      lockboxCode: json['lockbox_code']?.toString(),
      lockboxPhotoUrl: json['lockbox_photo_url']?.toString(),
      lockboxZoomedPhotoUrl: json['lockbox_zoomed_photo_url']?.toString(),
      totalKeySets: (json['total_key_sets'] as num?)?.toInt(),
      keysPhotoUrl: json['keys_photo_url']?.toString(),
      keysData: keysData,
    );
  }
}
