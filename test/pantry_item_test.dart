import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/pantry_item.dart';

void main() {
  final today = DateTime(2026, 12, 2, 18, 45);

  test('Yesterday is Expired', () {
    final daysLeft = daysUntilExpiry(DateTime(2026, 12, 1), today);
    expect(daysLeft, -1);
    expect(expiryStatus(daysLeft), ExpiryStatus.expired);
  });

  test('Today remains Soon later in the day', () {
    final daysLeft = daysUntilExpiry(DateTime(2026, 12, 2), today);
    expect(daysLeft, 0);
    expect(expiryStatus(daysLeft), ExpiryStatus.soon);
  });

  test('Six calendar days away is Soon', () {
    final daysLeft = daysUntilExpiry(DateTime(2026, 12, 8), today);
    expect(daysLeft, 6);
    expect(expiryStatus(daysLeft), ExpiryStatus.soon);
  });

  test('Seven calendar days away is OK', () {
    final daysLeft = daysUntilExpiry(DateTime(2026, 12, 9), today);
    expect(daysLeft, 7);
    expect(expiryStatus(daysLeft), ExpiryStatus.ok);
  });

  test('Name is the primary sort key, ignoring case', () {
    final milk = PantryItem(id: 1, name: 'Milk', expiryDate: today, price: 2);
    final apples = PantryItem(
      id: 2,
      name: 'apples',
      expiryDate: DateTime(2026, 12, 9),
      price: 3,
    );
    final items = [milk, apples]..sort(comparePantryItems);
    expect(items, [apples, milk]);
  });

  test('Earlier expiry breaks ties between equal names', () {
    final later = PantryItem(
      id: 1,
      name: 'Milk',
      expiryDate: DateTime(2026, 12, 7),
      price: 2,
    );
    final earlier = PantryItem(
      id: 2,
      name: 'milk',
      expiryDate: DateTime(2026, 12, 4),
      price: 3,
    );
    final items = [later, earlier]..sort(comparePantryItems);
    expect(items, [earlier, later]);
  });
  test('The sort compares calendar dates for items with the same name', () {
    final morning = PantryItem(
      id: 1,
      name: 'Milk',
      expiryDate: DateTime(2026, 12, 7, 8),
      price: 2,
    );
    final evening = PantryItem(
      id: 2,
      name: 'Milk',
      expiryDate: DateTime(2026, 12, 7, 21),
      price: 2,
    );
    expect(comparePantryItems(morning, evening), 0);
  });

  test('Price displays two decimal places in USD', () {
    expect(priceText(0), '0.00 USD');
    expect(priceText(3.5), '3.50 USD');
  });
}
