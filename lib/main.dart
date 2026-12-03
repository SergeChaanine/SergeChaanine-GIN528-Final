import 'package:material_ui/material_ui.dart';

import 'item_details.dart';
import 'item_form.dart';
import 'pantry_item.dart';
import 'pantry_store.dart';
import 'status_label.dart';

void main() => runApp(const PocketPantryApp());

/// Supplies the app-wide theme and starts navigation at the pantry list.
class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF38624B));
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        appBarTheme: const AppBarThemeData(
          backgroundColor: Color(0xFFF7F8F4),
          centerTitle: false,
        ),
        inputDecorationTheme: const InputDecorationThemeData(
          border: OutlineInputBorder(),
        ),
      ),
      home: const PantryScreen(),
    );
  }
}

/// Shows the saved pantry and opens the Add and Details screens.
class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

// Owns the in-memory list while this screen is mounted.
class _PantryScreenState extends State<PantryScreen> {
  final _store = PantryStore();
  List<PantryItem> _items = [];
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    // Read storage once at startup because build can run many times.
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final items = await _store.load();
      // A storage request can finish after the screen has been removed.
      if (mounted) setState(() => _items = items..sort(comparePantryItems));
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveItems(List<PantryItem> items) async {
    items.sort(comparePantryItems);
    // Update the visible list after storage succeeds so a failed write keeps
    // the previous list on screen.
    await _store.save(items);
    if (mounted) setState(() => _items = items);
  }

  Future<void> _saveItem(PantryItem item) async {
    // Work on a copy. The ID identifies an edit even when the name changes.
    final updated = [..._items];
    final index = updated.indexWhere((current) => current.id == item.id);
    if (index == -1) {
      updated.add(item);
    } else {
      updated[index] = item;
    }
    await _saveItems(updated);
  }

  Future<void> _deleteItem(int id) {
    return _saveItems(_items.where((item) => item.id != id).toList());
  }

  void _add() {
    // Start above the largest ID currently in the pantry.
    var nextId = 1;
    for (final item in _items) {
      if (item.id >= nextId) nextId = item.id + 1;
    }
    Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) => ItemForm(itemId: nextId, onSave: _saveItem),
      ),
    );
  }

  void _openDetails(PantryItem item) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            ItemDetails(item: item, onSave: _saveItem, onDelete: _deleteItem),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Derive status from the current date whenever the list rebuilds.
    final today = DateTime.now();
    final ready = !_loading && !_loadFailed;
    return Scaffold(
      appBar: AppBar(
        title: Text(ready ? 'PocketPantry (${_items.length})' : 'PocketPantry'),
      ),
      floatingActionButton: ready
          ? FloatingActionButton(
              onPressed: _add,
              tooltip: 'Add item',
              child: const Icon(Icons.add),
            )
          : null,
      body: SafeArea(child: _buildBody(today)),
    );
  }

  Widget _buildBody(DateTime today) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load your pantry.'),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.kitchen_outlined,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text('Your pantry is empty.'),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _items[index];
        final days = daysUntilExpiry(item.expiryDate, today);
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: ListTile(
            onTap: () => _openDetails(item),
            title: Text(item.name),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusLabel(expiryStatus(days)),
                  Text(daysLeftText(days)),
                  Text(priceText(item.price)),
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}
