import 'package:intl/intl.dart';

class LeaseTenant {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phoneNumber;

  const LeaseTenant({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
  });

  factory LeaseTenant.fromJson(Map<String, dynamic> json) => LeaseTenant(
        id: json['id']?.toString(),
        firstName: json['first_name']?.toString(),
        lastName: json['last_name']?.toString(),
        email: json['email']?.toString(),
        phoneNumber: json['phone_number']?.toString(),
      );

  String get fullName =>
      [firstName, lastName].where((s) => s != null && s.isNotEmpty).join(' ');
}

class LeaseProperty {
  final String? id;
  final String? address;
  final String? city;

  const LeaseProperty({this.id, this.address, this.city});

  factory LeaseProperty.fromJson(Map<String, dynamic> json) => LeaseProperty(
        id: json['id']?.toString(),
        address: json['address']?.toString(),
        city: json['city']?.toString(),
      );

  String get fullAddress =>
      [address, city].where((s) => s != null && s.isNotEmpty).join(', ');
}

class LeaseCount {
  final int leaseRenewals;
  final int leaseTerminations;
  final int rentPayments;
  final int leaseViolations;

  const LeaseCount({
    this.leaseRenewals = 0,
    this.leaseTerminations = 0,
    this.rentPayments = 0,
    this.leaseViolations = 0,
  });

  factory LeaseCount.fromJson(Map<String, dynamic> json) => LeaseCount(
        leaseRenewals: (json['lease_renewals'] as num?)?.toInt() ?? 0,
        leaseTerminations: (json['lease_terminations'] as num?)?.toInt() ?? 0,
        rentPayments: (json['rent_payments'] as num?)?.toInt() ?? 0,
        leaseViolations: (json['lease_violations'] as num?)?.toInt() ?? 0,
      );
}

class LeaseModel {
  final String? id;
  final String? leaseNumber;
  final String? title;
  final String? description;
  final String? tenantId;
  final String? agentId;
  final String? leaseType;
  final String? status;
  final num? monthlyRent;
  final num? firstMonthRent;
  final num? lastMonthRent;
  final num? keyDeposit;
  final num? securityDeposit;
  final num? petDeposit;
  final int? rentDueDay;
  final int? lateFeeDays;
  final int? noticePeriodDays;
  final int? maxOccupants;
  final int? parkingCount;
  final int? storageCount;
  final int? renewalNoticeDays;
  final bool? petsAllowed;
  final bool? smokingAllowed;
  final bool? sublettingAllowed;
  final bool? parkingIncluded;
  final bool? autoRenewal;
  final bool? notarized;
  final String? paymentMethod;
  final String? utilitiesIncluded;
  final String? leaseTemplateId;
  final String? witnessName;
  final String? specialConditions;
  final String? notes;
  final String? leaseDocumentUrl;
  final List<String>? addendumUrls;
  final String? propertyId;
  final String? currency;
  final DateTime? startDate;
  final DateTime? moveInDate;
  final DateTime? moveOutDate;
  final DateTime? endDate;
  final DateTime? signedDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final LeaseTenant? tenant;
  final LeaseProperty? property;
  final LeaseCount? count;

  const LeaseModel({
    this.id,
    this.leaseNumber,
    this.title,
    this.description,
    this.tenantId,
    this.agentId,
    this.leaseType,
    this.status,
    this.monthlyRent,
    this.firstMonthRent,
    this.lastMonthRent,
    this.keyDeposit,
    this.securityDeposit,
    this.petDeposit,
    this.rentDueDay,
    this.lateFeeDays,
    this.noticePeriodDays,
    this.maxOccupants,
    this.parkingCount,
    this.storageCount,
    this.renewalNoticeDays,
    this.petsAllowed,
    this.smokingAllowed,
    this.sublettingAllowed,
    this.parkingIncluded,
    this.autoRenewal,
    this.notarized,
    this.paymentMethod,
    this.utilitiesIncluded,
    this.leaseTemplateId,
    this.witnessName,
    this.specialConditions,
    this.notes,
    this.leaseDocumentUrl,
    this.addendumUrls,
    this.propertyId,
    this.currency,
    this.startDate,
    this.moveInDate,
    this.moveOutDate,
    this.endDate,
    this.signedDate,
    this.createdAt,
    this.updatedAt,
    this.tenant,
    this.property,
    this.count,
  });

  factory LeaseModel.fromJson(Map<String, dynamic> json) => LeaseModel(
        id: json['id']?.toString(),
        leaseNumber: json['lease_number']?.toString(),
        title: json['title']?.toString(),
        description: json['description']?.toString(),
        tenantId: json['tenant_id']?.toString(),
        agentId: json['agent_id']?.toString(),
        leaseType: json['lease_type']?.toString(),
        status: json['status']?.toString(),
        // Money columns arrive as numbers from some endpoints and as strings
        // (e.g. "250") from the reserves payload, so parse both.
        monthlyRent: _parseNum(json['monthly_rent']),
        firstMonthRent: _parseNum(json['first_month_rent']),
        lastMonthRent: _parseNum(json['last_month_rent']),
        keyDeposit: _parseNum(json['key_deposit']),
        securityDeposit: _parseNum(json['security_deposit']),
        petDeposit: _parseNum(json['pet_deposit']),
        rentDueDay: (json['rent_due_day'] as num?)?.toInt(),
        lateFeeDays: (json['late_fee_grace_days'] as num?)?.toInt(),
        noticePeriodDays: (json['notice_period_days'] as num?)?.toInt(),
        maxOccupants: (json['max_occupants'] as num?)?.toInt(),
        parkingCount: (json['parking_count'] as num?)?.toInt(),
        storageCount: (json['storage_count'] as num?)?.toInt(),
        renewalNoticeDays: (json['renewal_notice_days'] as num?)?.toInt(),
        petsAllowed: json['pets_allowed'] as bool?,
        smokingAllowed: json['smoking_allowed'] as bool?,
        sublettingAllowed: json['subletting_allowed'] as bool?,
        parkingIncluded: json['parking_included'] as bool?,
        autoRenewal: json['auto_renewal'] as bool?,
        notarized: json['notarized'] as bool?,
        paymentMethod: json['payment_method']?.toString(),
        utilitiesIncluded: json['utilities_included']?.toString(),
        leaseTemplateId: json['lease_template_id']?.toString(),
        witnessName: json['witness_name']?.toString(),
        specialConditions: json['special_conditions']?.toString(),
        notes: json['notes']?.toString(),
        leaseDocumentUrl: json['lease_document_url']?.toString(),
        addendumUrls: (json['addendum_urls'] as List?)
            ?.map((e) => e.toString())
            .toList(),
        propertyId: json['property_id']?.toString(),
        currency: json['currency']?.toString() ?? 'CA',
        startDate: _parseDate(json['start_date']),
        moveInDate: _parseDate(json['move_in_date']),
        moveOutDate: _parseDate(json['move_out_date']),
        endDate: _parseDate(json['end_date']),
        signedDate: _parseDate(json['signed_date']),
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
        tenant: json['tenant'] is Map<String, dynamic>
            ? LeaseTenant.fromJson(json['tenant'] as Map<String, dynamic>)
            : null,
        property: json['property'] is Map<String, dynamic>
            ? LeaseProperty.fromJson(json['property'] as Map<String, dynamic>)
            : null,
        count: json['_count'] is Map<String, dynamic>
            ? LeaseCount.fromJson(json['_count'] as Map<String, dynamic>)
            : null,
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  static num? _parseNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  String get rentDueDayLabel {
    if (rentDueDay == null) return '';
    final suffix = _ordinalSuffix(rentDueDay!);
    return 'On the $rentDueDay$suffix';
  }

  String get leaseTypeLabel {
    switch (leaseType?.toUpperCase()) {
      case 'MONTH_TO_MONTH':
        return 'Month to month';
      case 'FIXED_TERM':
        return 'Fixed term';
      default:
        return leaseType ?? '';
    }
  }

  String get statusLabel {
    switch (status?.toUpperCase()) {
      case 'DRAFT':
        return 'Draft';
      case 'ACTIVE':
        return 'Active';
      case 'EXPIRED':
        return 'Expired';
      case 'TERMINATED':
        return 'Terminated';
      default:
        return status ?? '';
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String formatAmount(num? amount) {
    if (amount == null) return '';
    final cur = currency ?? 'CA';
    final formatted = NumberFormat('#,##0.00').format(amount.toDouble());
    return '$cur \$$formatted';
  }

  static String _ordinalSuffix(int n) {
    if (n >= 11 && n <= 13) return 'th';
    switch (n % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
