import 'package:material_ui/material_ui.dart';

import 'pantry_item.dart';
import 'product_lookup.dart';

/// Uses one form for Add and Edit. An existing item supplies the edit values.
class ItemForm extends StatefulWidget {
  const ItemForm({
    super.key,
    required this.itemId,
    required this.onSave,
    this.item,
  });

  final int itemId;
  final PantryItem? item;
  // The pantry screen supplies this callback and owns the saved list.
  final Future<void> Function(PantryItem) onSave;

  @override
  State<ItemForm> createState() => _ItemFormState();
}

enum _EntryMethod { manual, barcode }

// Owns the current draft and tracks lookup and save progress.
class _ItemFormState extends State<ItemForm> {
  // This key lets the Save handler run all of the form validators.
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _barcode;
  DateTime? _expiryDate;
  _EntryMethod _entryMethod = _EntryMethod.manual;
  bool _saving = false;
  bool _lookingUp = false;
  bool _hasBarcodeMatch = false;
  String? _lookupError;

  bool get _barcodeFirst =>
      widget.item == null && _entryMethod == _EntryMethod.barcode;

  // The barcode-first flow reveals the remaining fields after a name is found.
  bool get _showDetails => !_barcodeFirst || _hasBarcodeMatch;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name);
    _price = TextEditingController(text: item?.price.toString());
    _barcode = TextEditingController(text: item?.barcode);
    _expiryDate = item?.expiryDate;
  }

  // Release the text controllers when Flutter removes this form.
  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _barcode.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    // New items start at today. Editing allows a historical expiry date.
    final firstDate = widget.item == null ? today : DateTime(1900);
    final selected = field.value ?? today;
    final date = await showDatePicker(
      context: context,
      initialDate: selected.isBefore(firstDate) ? firstDate : selected,
      firstDate: firstDate,
      lastDate: DateTime(9999, 12, 31),
    );
    if (field.mounted && date != null) {
      // Keep the draft date across mode changes and update the mounted field.
      _expiryDate = date;
      field.didChange(date);
    }
  }

  Future<void> _lookUp() async {
    final barcode = _barcode.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupError = 'Enter a barcode to look up.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _lookupError = null;
      _lookingUp = true;
    });
    try {
      // A null result means no named product. An exception means lookup failed.
      final name = await lookupProductName(barcode);
      if (!mounted) return;
      if (name == null) {
        setState(() => _lookupError = 'Product not found');
      } else {
        _name.text = name;
        _hasBarcodeMatch = true;
      }
    } on Exception {
      if (mounted) {
        setState(() => _lookupError = 'No connection, try again');
      }
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  Future<void> _save() async {
    if (!_showDetails || _saving || _lookingUp) return;
    // Validation guarantees a selected date and a parseable price below.
    if (!_formKey.currentState!.validate()) return;
    final price = double.parse(_price.text.trim());
    final item = PantryItem(
      id: widget.itemId,
      name: _name.text.trim(),
      expiryDate: _expiryDate!,
      price: price == 0 ? 0 : price,
      barcode: _barcode.text.trim(),
    );

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      // Wait for the pantry to save before returning the item to the caller.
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

  Widget _buildBarcodeLookup({required bool prominent}) {
    final onPressed = _saving || _lookingUp ? null : _lookUp;
    final icon = _lookingUp
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.search);
    const label = Text('Look up');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _barcode,
          enabled: !_saving && !_lookingUp,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: prominent ? 'Barcode' : 'Barcode (optional)',
            errorText: _lookupError,
          ),
          // A changed barcode needs a fresh lookup.
          onChanged: (_) {
            if (_lookupError != null || _hasBarcodeMatch) {
              setState(() {
                _lookupError = null;
                _hasBarcodeMatch = false;
              });
            }
          },
        ),
        if (prominent) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onPressed,
              icon: icon,
              label: label,
            ),
          ),
        ] else
          TextButton.icon(onPressed: onPressed, icon: icon, label: label),
      ],
    );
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isAdding) ...[
                    SegmentedButton<_EntryMethod>(
                      segments: const [
                        ButtonSegment(
                          value: _EntryMethod.manual,
                          label: Text('Add manually'),
                        ),
                        ButtonSegment(
                          value: _EntryMethod.barcode,
                          label: Text('Use barcode'),
                        ),
                      ],
                      selected: {_entryMethod},
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                      onSelectionChanged: _saving || _lookingUp
                          ? null
                          : (selection) {
                              FocusScope.of(context).unfocus();
                              setState(() => _entryMethod = selection.single);
                            },
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_barcodeFirst) ...[
                    _buildBarcodeLookup(prominent: true),
                    if (_showDetails) const SizedBox(height: 20),
                  ],
                  if (_showDetails) ...[
                    TextFormField(
                      controller: _name,
                      enabled: !_saving && !_lookingUp,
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
                      initialValue: _expiryDate,
                      validator: (date) {
                        if (date == null) return 'Choose an expiry date.';
                        if (isAdding &&
                            daysUntilExpiry(date, DateTime.now()) < 0) {
                          return 'Choose today or a future date.';
                        }
                        return null;
                      },
                      builder: (field) {
                        final date = field.value;
                        return InkWell(
                          onTap: _saving ? null : () => _pickDate(field),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Expiry date',
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                              ),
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
                      decoration: const InputDecoration(
                        labelText: 'Price (USD)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      // Reject invalid numbers, infinity, NaN, and negatives.
                      // Zero is a valid price.
                      validator: (value) {
                        final price = double.tryParse(value?.trim() ?? '');
                        if (price == null || !price.isFinite || price < 0) {
                          return 'Enter a price of 0 or more.';
                        }
                        return null;
                      },
                    ),
                    if (!isAdding) ...[
                      const SizedBox(height: 16),
                      _buildBarcodeLookup(prominent: false),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _saving || _lookingUp ? null : _save,
                      child: Text(_saving ? 'Saving...' : 'Save item'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
