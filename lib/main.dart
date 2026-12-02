import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'PocketPantry',
      home: Scaffold(
        appBar: AppBar(title: const Text('PocketPantry')),
        body: const Center(child: Text('Your pantry is empty.')),
      ),
    ),
  );
}
