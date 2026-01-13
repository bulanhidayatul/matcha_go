import 'package:flutter/material.dart';
import 'model_matcha.dart';
import 'api_service.dart';

class EditMenuPage extends StatefulWidget {
  final Matcha matcha;

  const EditMenuPage({super.key, required this.matcha});

  @override
  State<EditMenuPage> createState() => _EditMenuPageState();
}

class _EditMenuPageState extends State<EditMenuPage> {
  late TextEditingController nama;
  late TextEditingController desc;
  late TextEditingController harga;

  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    nama = TextEditingController(text: widget.matcha.name);
    desc = TextEditingController(text: widget.matcha.desc);
    harga = TextEditingController(text: widget.matcha.price.toString());
  }

  @override
  void dispose() {
    nama.dispose();
    desc.dispose();
    harga.dispose();
    super.dispose();
  }

  Future<void> _saveMenu() async {
    if (nama.text.isEmpty || desc.text.isEmpty || harga.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    final int? price = int.tryParse(harga.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga harus berupa angka')),
      );
      return;
    }

    try {
      final updatedMenu = Matcha(
        nama.text,
        desc.text,
        price,
        id: widget.matcha.id,
      );

      final result =
          await apiService.updateMenu(widget.matcha.id!, updatedMenu);

      if (!mounted) return;
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update menu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Menu"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E8), Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(
                  labelText: "Nama",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: desc,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Harga",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveMenu,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text("Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
