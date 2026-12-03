import 'package:material_ui/material_ui.dart';

import 'item_form.dart';
import 'pantry_item.dart';
import 'status_label.dart';

/// Displays one item and delegates storage changes to the pantry screen.
class ItemDetails extends StatefulWidget {
  const ItemDetails({
    super.key,
    required this.item,
    required this.onSave,
    required this.onDelete,
  });

  final PantryItem item;
  final Future<void> Function(PantryItem) onSave;
  final Future<void> Function(int) onDelete;

  @override
  State<ItemDetails> createState() => _ItemDetailsState();
}

// Keeps the displayed item current after a successful Edit.
class _ItemDetailsState extends State<ItemDetails> {
  late PantryItem _item;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _edit() async {
    final revised = await Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) =>
            ItemForm(itemId: _item.id, item: _item, onSave: widget.onSave),
      ),
    );
    // The form's save callback updates the pantry. Its route result updates
    // this screen. Leaving Edit without saving returns null.
    if (mounted && revised != null) setState(() => _item = revised);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // Cancel returns false and dismissing the dialog returns null.
    // Only an explicit confirmation proceeds to deletion.
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await widget.onDelete(_item.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete the item. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = daysUntilExpiry(_item.expiryDate, DateTime.now());
    final formattedDate = MaterialLocalizations.of(context)
        .formatFullDate(_item.expiryDate);

    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Item details')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(_item.name, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusLabel(expiryStatus(days)),
                  Text(daysLeftText(days)),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Expiry date'),
                subtitle: Text(formattedDate),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.sell_outlined),
                title: const Text('Price'),
                subtitle: Text(priceText(_item.price)),
              ),
              if (_item.barcode.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Barcode'),
                  subtitle: Text(_item.barcode),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _deleting ? null : _edit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              TextButton(
                onPressed: _deleting ? null : _delete,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: Text(_deleting ? 'Deleting...' : 'Delete'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
