class RoadsideInputValidation {
  static const double minFuelQuantityLitres = 0.5;
  static const double maxFuelQuantityLitres = 200;
  static const double maxPaymentEstimateInr = 50000;

  static double? _parseFiniteDecimal(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  static String? fuelQuantity(String? value) {
    final quantity = _parseFiniteDecimal(value);
    if (quantity == null) return 'Enter fuel quantity in litres';
    if (quantity < minFuelQuantityLitres || quantity > maxFuelQuantityLitres) {
      return 'Use 0.5–200 litres';
    }
    return null;
  }

  static bool isFuelQuantityValid(String? value) => fuelQuantity(value) == null;

  static bool isPaymentEstimateValid(String? value) =>
      paymentEstimate(value) == null;

  /// Fetched GPS coordinates are valid only while the visible location text
  /// still matches the evidence produced by the location lookup. If a user
  /// edits that text, the old coordinates must not follow the new landmark.
  static bool locationTextMatchesFetchedEvidence({
    required String currentLocationText,
    required String? fetchedLocationText,
  }) {
    final fetched = fetchedLocationText;
    if (fetched == null || fetched.isEmpty) return false;
    return currentLocationText == fetched;
  }

  static String? paymentEstimate(String? value) {
    final clean = (value ?? '').trim();
    if (clean.isEmpty) return null;

    final amount = _parseFiniteDecimal(value);
    if (amount == null || amount <= 0) {
      return 'Enter a valid payment estimate';
    }
    if (amount > maxPaymentEstimateInr) {
      return 'Use up to ₹50,000';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    final clean = (value ?? '').trim();
    if (clean.isEmpty) return 'Enter a contact number';
    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(clean)) {
      return 'Use digits, spaces, + or - only';
    }
    final digits = clean.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a plausible phone number';
    }
    return null;
  }
}
