

enum LoginOpeningPage {
  normal,
  propertyDetails,
  // error,
  // noData,
}

/// Distinguishes property wishlists from reel (tour) wishlists. Sent to the
/// wishlist APIs via [WishlistType.name] (`PROPERTY` / `REEL`); REEL payloads
/// use `reel_ids` instead of `property_ids`.
enum WishlistType { PROPERTY, REEL }