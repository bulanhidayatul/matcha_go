import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'model_matcha.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'matcha_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE menu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        desc TEXT NOT NULL,
        price INTEGER NOT NULL
      )
    ''');

    await db.insert('menu', {'name': '🍓Matcha Strawberry', 'desc': 'Minuman matcha dengan perpaduan rasa stroberi segar', 'price': 22000});
    await db.insert('menu', {'name': '🥥Matcha Coconut', 'desc': 'Matcha dengan campuran santan kelapa yang creamy', 'price': 21000});
    await db.insert('menu', {'name': '🍫Matcha Coklat', 'desc': 'Perpaduan matcha dan coklat yang manis dan lembut', 'price': 23000});
    await db.insert('menu', {'name': '🧀Matcha Cheese', 'desc': 'Matcha dengan topping keju yang gurih dan creamy', 'price': 24000});
    await db.insert('menu', {'name': '🌿Pure Matcha', 'desc': 'Matcha murni tanpa campuran, rasa autentik', 'price': 20000});
    await db.insert('menu', {'name': '🍦Matcha Vanilla', 'desc': 'Matcha dengan aroma vanilla yang lembut', 'price': 21000});
    await db.insert('menu', {'name': '🍯Matcha Caramel', 'desc': 'Matcha dengan saus karamel manis', 'price': 23000});
    await db.insert('menu', {'name': '🌰Matcha Almond', 'desc': 'Matcha dengan sentuhan kacang almond', 'price': 25000});
    await db.insert('menu', {'name': '🍵Matcha Latte', 'desc': 'Matcha dengan susu creamy dan lembut', 'price': 24000});
  }

  Future<List<Matcha>> fetchMenus() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('menu');
    return List.generate(maps.length, (i) {
      return Matcha(
        maps[i]['name'],
        maps[i]['desc'],
        maps[i]['price'],
        id: maps[i]['id'],
      );
    });
  }

  Future<Matcha> createMenu(Matcha menu) async {
    final db = await database;
    final id = await db.insert('menu', {
      'name': menu.name,
      'desc': menu.desc,
      'price': menu.price,
    });
    return Matcha(menu.name, menu.desc, menu.price, id: id);
  }

  Future<Matcha> updateMenu(int id, Matcha menu) async {
    final db = await database;
    await db.update(
      'menu',
      {
        'name': menu.name,
        'desc': menu.desc,
        'price': menu.price,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return Matcha(menu.name, menu.desc, menu.price, id: id);
  }

  Future<void> deleteMenu(int id) async {
    final db = await database;
    await db.delete(
      'menu',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
