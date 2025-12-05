import 'package:flutter/material.dart';
// CHECK THIS IMPORT: If it is red, fix it to match your project name!
import 'package:my_first_flutter_app/services/firestore_service.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _pointController = TextEditingController();

  // Function to Show Dialog (Used for both Create and Edit)
  void _showDialog({Item? item}) {
    // If editing, fill the text boxes with existing data
    if (item != null) {
      _nameController.text = item.name;
      _pointController.text = item.point.toString();
    } else {
      // If creating new, clear the boxes
      _nameController.clear();
      _pointController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? "Tambah Item" : "Edit Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Item"),
            ),
            TextField(
              controller: _pointController,
              decoration: const InputDecoration(labelText: "Poin Item"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final String name = _nameController.text;
              final int point = int.tryParse(_pointController.text) ?? 0;

              if (name.isNotEmpty) {
                if (item == null) {
                  // If item is null, it means we are CREATING
                  _firestoreService.addItem(name, point);
                } else {
                  // If item exists, it means we are UPDATING
                  _firestoreService.updateItem(item.id, name, point);
                }
                Navigator.pop(context);
              }
            },
            child: Text(item == null ? "Simpan" : "Update"),
          ),
        ],
      ),
    );
  }

  // Function to Show Delete Confirmation
  void _showDeleteConfirmation(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Item?"),
        content: Text("Apakah Anda yakin ingin menghapus '$name'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cancel
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              // Call Delete Service
              _firestoreService.deleteItem(id);
              Navigator.pop(context); // Close dialog
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Item (CRUD)'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(), // Call without arguments to Create
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<Item>>(
        stream: _firestoreService.getItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final List<Item> items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text('Tidak ada item!'));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final Item item = items[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  // 1. EDIT ACTION: Tap the card to Edit
                  onTap: () => _showDialog(item: item),

                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),

                  // 2. DELETE ACTION: Trash icon on the right
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${item.point} Poin',
                          style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteConfirmation(item.id, item.name),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}