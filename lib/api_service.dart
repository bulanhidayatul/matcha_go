import 'database_service.dart';
import 'model_matcha.dart';

class ApiService {
  final DatabaseService _databaseService = DatabaseService();

  Future<List<Matcha>> fetchMenus() async {
    return await _databaseService.fetchMenus();
  }

  Future<Matcha> createMenu(Matcha menu) async {
    return await _databaseService.createMenu(menu);
  }

  Future<Matcha> updateMenu(int id, Matcha menu) async {
    return await _databaseService.updateMenu(id, menu);
  }

  Future<void> deleteMenu(int id) async {
    await _databaseService.deleteMenu(id);
  }
}
