part of '../add_property_state.dart';

class PricingInfoState {
  final String? price;
  final bool utilityIncluded;

  PricingInfoState({this.price, this.utilityIncluded = false});

  PricingInfoState copyWith({
    NullableValue<String>? price,
    bool? utilityIncluded,
  }) {
    return PricingInfoState(
      price: price != null ? price.value : this.price,
      utilityIncluded: utilityIncluded ?? this.utilityIncluded,
    );
  }
}
