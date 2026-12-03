import 'package:material_ui/material_ui.dart';

import 'pantry_item.dart';

/// Renders the status calculated by the pantry list or Details screen.
class StatusLabel extends StatelessWidget {
  const StatusLabel(this.status, {super.key});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    // Each status produces a pair of colors for the badge and its text.
    final (background, foreground) = switch (status) {
      ExpiryStatus.expired => (
        const Color(0xFFFCE6E4),
        const Color(0xFF912D27),
      ),
      ExpiryStatus.soon => (const Color(0xFFFFEDCF), const Color(0xFF754500)),
      ExpiryStatus.ok => (const Color(0xFFE1F1E2), const Color(0xFF235638)),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
