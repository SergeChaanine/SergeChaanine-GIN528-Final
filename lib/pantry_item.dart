// The last digit of student ID 201402339 maps to a six-day threshold.
const soonThresholdDays = 6;

/// Pairs each expiry category with the label used on screen.
enum ExpiryStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ExpiryStatus(this.label);

  final String label;
}

/// An immutable pantry record. An edit creates a new record with the same ID.
class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.price,
    this.barcode = '',
  });

  final int id;
  final String name;
  final DateTime expiryDate;
  final double price;
  final String barcode;

  /// Restores a record from storage. JSON prices can be integers or decimals.
  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as int,
      name: json['name'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      price: (json['price'] as num).toDouble(),
      // A saved record may have no barcode field.
      barcode: json['barcode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // Store the calendar date only because expiry has no time of day.
      'expiryDate': expiryDate.toIso8601String().split('T').first,
      'price': price,
      'barcode': barcode,
    };
  }
}

// UTC date-only values keep calendar arithmetic independent of clock changes.
DateTime _calendarDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

int daysUntilExpiry(DateTime expiryDate, DateTime today) =>
    _calendarDay(expiryDate).difference(_calendarDay(today)).inDays;

/// A negative day count is Expired. Zero through six is Soon.
ExpiryStatus expiryStatus(int daysLeft) {
  if (daysLeft < 0) return ExpiryStatus.expired;
  if (daysLeft <= soonThresholdDays) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

String daysLeftText(int daysLeft) {
  if (daysLeft == 0) return 'today';
  final count = daysLeft.abs();
  final unit = count == 1 ? 'day' : 'days';
  return daysLeft > 0 ? 'in $count $unit' : '$count $unit ago';
}

/// The ID digits sum to 24. Dividing by three leaves zero, selecting USD.
/// The display always shows two decimal places.
String priceText(double price) {
  // Dart uses scientific notation for this range, where doubles are whole.
  if (price >= 1e21) return '${BigInt.from(price)}.00 USD';
  return '${price.toStringAsFixed(2)} USD';
}

/// The odd second-to-last ID digit selects alphabetical order, ignoring case.
/// When names match, the earlier calendar expiry comes first.
int comparePantryItems(PantryItem a, PantryItem b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName == 0
      ? _calendarDay(a.expiryDate).compareTo(_calendarDay(b.expiryDate))
      : byName;
}
