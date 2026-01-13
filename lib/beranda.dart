import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'login.dart';
import 'detail.dart';
import 'tambah_menu.dart';
import 'model_matcha.dart';
import 'api_service.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  List<Matcha> menu = [];
  final ApiService apiService = ApiService();
  String _searchQuery = '';
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
    _loadMenu();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPromoIfNeeded();
    });
  }

  Future<void> _pesanViaWhatsApp(String namaMenu, int harga) async {
    final String nomorWA = "62882007182692"; 
    final String pesan = "Halo Admin, saya ingin memesan *$namaMenu* seharga *Rp $harga*. Apakah stoknya tersedia?";
    final Uri url = Uri.parse("https://wa.me/$nomorWA?text=${Uri.encodeComponent(pesan)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
      );
    }
  }

  Future<void> _loadUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userRole = prefs.getString("role");
    });
  }

  Future<void> _loadMenu() async {
    try {
      final fetchedMenu = await apiService.fetchMenus();
      if (!mounted) return;
      setState(() {
        menu = fetchedMenu;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load menu')),
      );
    }
  }

  Future<void> _addMenu(Matcha newMenu) async {
    try {
      final createdMenu = await apiService.createMenu(newMenu);
      if (!mounted) return;
      setState(() {
        menu.add(createdMenu);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add menu')),
      );
    }
  }

  Future<void> _updateMenu(int index, Matcha updatedMenu) async {
    try {
      final updated =
          await apiService.updateMenu(menu[index].id!, updatedMenu);
      if (!mounted) return;
      setState(() {
        menu[index] = updated;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update menu')),
      );
    }
  }

  Future<void> _deleteMenu(int index) async {
    try {
      await apiService.deleteMenu(menu[index].id!);
      if (!mounted) return;
      setState(() {
        menu.removeAt(index);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete menu')),
      );
    }
  }

  Future<void> _showPromoIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final hasShownPromo = prefs.getBool('hasShownPromo') ?? false;

    if (!hasShownPromo && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Special Matcha Promotion: 20% off on all items!'),
          duration: Duration(seconds: 5),
        ),
      );
      await prefs.setBool('hasShownPromo', true);
    }
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  List<Matcha> get filteredMenu {
    if (_searchQuery.isEmpty) return menu;
    return menu
        .where((m) =>
            m.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: SizedBox(
          height: 40,
          child: TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search menu...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),
      floatingActionButton: _userRole == "admin"
          ? FloatingActionButton(
              backgroundColor: Colors.green,
              child: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TambahMenuPage()),
                );
                if (result != null) {
                  await _addMenu(result);
                }
              },
            )
          : null,
      body: Container(
        color: const Color(0xFFFDF8FF),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredMenu.length,
          itemBuilder: (context, index) {
            final matcha = filteredMenu[index];
            final originalIndex = menu.indexOf(matcha);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  matcha.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Rp ${matcha.price}"),
                trailing: IconButton(
                  icon: const Icon(Icons.message_outlined, color: Colors.green),
                  onPressed: () {
                    _pesanViaWhatsApp(matcha.name, matcha.price);
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        matcha: matcha,
                        onDelete: () => _deleteMenu(originalIndex),
                        onEdit: (updated) =>
                            _updateMenu(originalIndex, updated),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}