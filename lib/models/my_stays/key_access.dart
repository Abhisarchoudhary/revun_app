/// Per-stay key access record returned nested inside `/my-stays/reserves`
/// (Group E) or directly from `GET /my-stays/key-access?tenant_stay_id=<id>`.
///
/// Mirrors the move-in → end-of-lease lifecycle:
/// `GRANTED → RETRIEVED → RETURNED`. Every field is nullable because the
/// backend populates them progressively as the tenant moves through the flow.
class KeyAccess {
  /// `GRANTED` | `RETRIEVED` | `RETURNED`.
  final String? status;
  final DateTime? accessTime;
  final DateTime? returnDeadline;

  /// Key name (e.g. `front_door`) -> quantity actually retrieved by the tenant
  /// (the "Confirm Retrieval" checklist).
  final Map<String, int> keysRetrieved;

  final bool? liabilityAgreed;
  final DateTime? retrievedAt;
  final DateTime? returnedAt;

  final KeyLockbox? lockbox;
  final List<KeyMedia> media;

  const KeyAccess({
    this.status,
    this.accessTime,
    this.returnDeadline,
    this.keysRetrieved = const {},
    this.liabilityAgreed,
    this.retrievedAt,
    this.returnedAt,
    this.lockbox,
    this.media = const [],
  });

  /// Total number of keys across all entries in [keysRetrieved].
  int get totalKeysRetrieved =>
      keysRetrieved.values.fold(0, (sum, quantity) => sum + quantity);

  bool get isRetrieved => status?.toUpperCase() == 'RETRIEVED';
  bool get isReturned => status?.toUpperCase() == 'RETURNED';
  bool get isGranted => status?.toUpperCase() == 'GRANTED';

  factory KeyAccess.fromJson(Map<String, dynamic> json) => KeyAccess(
        status: json['status']?.toString(),
        accessTime: _parseDate(json['access_time']),
        returnDeadline: _parseDate(json['return_deadline']),
        keysRetrieved: _parseKeyQuantities(json['keys_retrieved']),
        liabilityAgreed: json['liability_agreed'] as bool?,
        retrievedAt: _parseDate(json['retrieved_at']),
        returnedAt: _parseDate(json['returned_at']),
        lockbox: json['lockbox'] is Map<String, dynamic>
            ? KeyLockbox.fromJson(json['lockbox'] as Map<String, dynamic>)
            : null,
        media: json['media'] is List
            ? (json['media'] as List)
                .whereType<Map<String, dynamic>>()
                .map(KeyMedia.fromJson)
                .toList()
            : const [],
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  /// Parses a `{ "front_door": 1 }` style map into `Map<String, int>`, tolerating
  /// both flat int values and `{ "quantity": n }` nested objects.
  static Map<String, int> _parseKeyQuantities(dynamic value) {
    final result = <String, int>{};
    if (value is Map<String, dynamic>) {
      value.forEach((key, raw) {
        if (raw is num) {
          result[key] = raw.toInt();
        } else if (raw is Map<String, dynamic>) {
          result[key] = (raw['quantity'] as num?)?.toInt() ?? 0;
        }
      });
    }
    return result;
  }
}

/// Lockbox info attached to a [KeyAccess] record (property-level data that the
/// owner configures once).
class KeyLockbox {
  final String? lockboxNumber;
  final String? lockboxCode;
  final String? lockboxLocation;

  const KeyLockbox({
    this.lockboxNumber,
    this.lockboxCode,
    this.lockboxLocation,
  });

  factory KeyLockbox.fromJson(Map<String, dynamic> json) => KeyLockbox(
        lockboxNumber: json['lockbox_number']?.toString(),
        lockboxCode: json['lockbox_code']?.toString(),
        lockboxLocation: json['lockbox_location']?.toString(),
      );
}

/// A single key/lockbox photo or video (uploaded by the owner via
/// `POST /properties2/keys/upload-photo`).
class KeyMedia {
  /// e.g. `front_door`, `back_door`, `lockbox`, `lockbox_zoomed`.
  final String? keyType;

  /// `PHOTO` | `VIDEO`.
  final String? mediaType;
  final String? url;

  const KeyMedia({this.keyType, this.mediaType, this.url});

  bool get isVideo => mediaType?.toUpperCase() == 'VIDEO';

  factory KeyMedia.fromJson(Map<String, dynamic> json) => KeyMedia(
        keyType: json['key_type']?.toString(),
        mediaType: json['media_type']?.toString(),
        url: json['url']?.toString() ??
            json['file_url']?.toString() ??
            json['image_url']?.toString(),
      );
}
