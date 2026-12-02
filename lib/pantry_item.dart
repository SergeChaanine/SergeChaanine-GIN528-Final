const soonThresholdDays = 6;

enum ExpiryStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ExpiryStatus(this.label);

  final String label;
}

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

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as int,
      name: json['name'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      price: (json['price'] as num).toDouble(),
      barcode: json['barcode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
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

String priceText(double price) {
  // Dart uses scientific notation for this range, where doubles are whole.
  if (price >= 1e21) return '${BigInt.from(price)}.00 USD';
  return '${price.toStringAsFixed(2)} USD';
}

int comparePantryItems(PantryItem a, PantryItem b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName == 0
      ? _calendarDay(a.expiryDate).compareTo(_calendarDay(b.expiryDate))
      : byName;
}
