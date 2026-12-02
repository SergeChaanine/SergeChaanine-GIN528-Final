import 'package:material_ui/material_ui.dart';

import 'pantry_item.dart';

class ItemForm extends StatefulWidget {
  const ItemForm({
    super.key,
    required this.itemId,
    required this.onSave,
    this.item,
  });

  final int itemId;
  final PantryItem? item;
  final Future<void> Function(PantryItem) onSave;

  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  DateTime? _expiryDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name);
    _price = TextEditingController(text: item?.price.toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = widget.item == null ? today : DateTime(1900);
    final selected = field.value ?? today;
    final date = await showDatePicker(
      context: context,
      initialDate: selected.isBefore(firstDate) ? firstDate : selected,
      firstDate: firstDate,
      lastDate: DateTime(9999, 12, 31),
    );
    if (field.mounted && date != null) field.didChange(date);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final price = double.parse(_price.text.trim());
    final item = PantryItem(
      id: widget.itemId,
      name: _name.text.trim(),
      expiryDate: _expiryDate!,
      price: price == 0 ? 0 : price,
    );

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.onSave(item);
      if (mounted) Navigator.of(context).pop(item);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the item. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdding = widget.item == null;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(isAdding ? 'Add item' : 'Edit item')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _name,
                  enabled: !_saving,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    final name = value?.trim() ?? '';
                    if (name.isEmpty) return 'Enter a name.';
                    if (name.characters.length > 40) {
                      return 'Use 40 characters or fewer.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  initialValue: widget.item?.expiryDate,
                  validator: (date) {
                    if (date == null) return 'Choose an expiry date.';
                    if (isAdding && daysUntilExpiry(date, DateTime.now()) < 0) {
                      return 'Choose today or a future date.';
                    }
                    return null;
                  },
                  onSaved: (date) => _expiryDate = date,
                  builder: (field) {
                    final date = field.value;
                    return InkWell(
                      onTap: _saving ? null : () => _pickDate(field),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Expiry date',
                          suffixIcon: const Icon(Icons.calendar_today_outlined),
                          errorText: field.errorText,
                        ),
                        child: Text(
                          date == null
                              ? 'Choose a date'
                              : MaterialLocalizations.of(context)
                                    .formatMediumDate(date),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _price,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Price (USD)'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  validator: (value) {
                    final price = double.tryParse(value?.trim() ?? '');
                    if (price == null || !price.isFinite || price < 0) {
                      return 'Enter a price of 0 or more.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
