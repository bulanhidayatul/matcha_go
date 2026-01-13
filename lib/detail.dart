import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model_matcha.dart';
import 'edit_menu.dart';
import 'api_service.dart';

class DetailPage extends StatefulWidget {
  final Matcha matcha;
  final VoidCallback onDelete;
  final Function(Matcha) onEdit;

  const DetailPage({
    super.key,
    required this.matcha,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService apiService = ApiService();

  int _quantity = 1;
  String? _userRole;
  String _selectedSugar = 'Normal Sugar';
  String _selectedTemperature = 'Ice';
  String _orderNotes = '';

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userRole = prefs.getString("role");
    });
  }

  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  Future<void> orderWA() async {
    final int totalPrice = widget.matcha.price * _quantity;

    String text =
        "Pesan ${_quantity}x ${widget.matcha.name}\n"
        "Total: Rp$totalPrice\n"
        "Suhu: $_selectedTemperature\n"
        "Gula: $_selectedSugar";

    if (_orderNotes.isNotEmpty) {
      text += "\nCatatan: $_orderNotes";
    }

    final Uri url = Uri.parse(
      "https://wa.me/62882007182692?text=${Uri.encodeComponent(text)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Menu"),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.matcha.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.matcha.desc,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Total Harga: Rp ${widget.matcha.price * _quantity}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// Quantity
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _decrementQuantity,
                    icon: const Icon(Icons.remove),
                    color: Colors.green,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _incrementQuantity,
                    icon: const Icon(Icons.add),
                    color: Colors.green,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildChoiceSection(
                title: "Pilihan Suhu",
                options: const ['Ice', 'Hot'],
                selectedValue: _selectedTemperature,
                onSelected: (val) {
                  setState(() {
                    _selectedTemperature = val;
                  });
                },
              ),

              const SizedBox(height: 20),

              _buildChoiceSection(
                title: "Pilihan Gula",
                options: const ['Normal Sugar', 'Less Sugar', 'No Sugar'],
                selectedValue: _selectedSugar,
                onSelected: (val) {
                  setState(() {
                    _selectedSugar = val;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Catatan Pesanan',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  _orderNotes = value;
                },
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: _userRole == "admin"
                    ? MainAxisAlignment.spaceEvenly
                    : MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: orderWA,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Pesan via WA"),
                  ),

                  if (_userRole == "admin") ...[
                    ElevatedButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditMenuPage(matcha: widget.matcha),
                          ),
                        );
                        if (!mounted) return;
                        if (result != null) {
                          widget.onEdit(result);
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Edit"),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          await apiService.deleteMenu(widget.matcha.id!);
                          if (!mounted) return;
                          widget.onDelete();
                          Navigator.pop(context);
                        } catch (_) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to delete menu'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Hapus"),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceSection({
    required String title,
    required List<String> options,
    required String selectedValue,
    required Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: options.map((opt) {
            return ChoiceChip(
              label: Text(opt),
              selected: selectedValue == opt,
              onSelected: (_) => onSelected(opt),
              selectedColor: Colors.green.withOpacity(0.2),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.green),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
