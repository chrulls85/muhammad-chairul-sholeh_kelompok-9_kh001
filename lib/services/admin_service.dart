import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  static int adminIdFromN(int n) => 2000 + n;

  // Mengambil seluruh data Admin (termasuk ID Admin 2000 + N)
  Future<List<Admin>> getAdmins({required int nimLastThree}) async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> rawList = jsonDecode(response.body) as List<dynamic>;
      final departments = [
        'System Security',
        'Network Operations',
        'Database Administration',
        'Cloud Infrastructure',
        'Academic Portal',
      ];

      final admins = rawList.take(5).toList().asMap().entries.map((entry) {
        final idx = entry.key;
        final map = Map<String, dynamic>.from(entry.value as Map<String, dynamic>);
        map['id'] = 2000 + ((map['id'] as num?)?.toInt() ?? (idx + 1));
        map['department'] = departments[idx % departments.length];
        return Admin.fromJson(map);
      }).toList();

      final customAdminId = adminIdFromN(nimLastThree);
      if (!admins.any((a) => a.id == customAdminId)) {
        admins.insert(
          0,
          Admin(
            id: customAdminId,
            name: 'Admin NIM $nimLastThree',
            email: 'admin$nimLastThree@kampus.ac.id',
            department: 'Information Systems',
          ),
        );
      }

      return admins;
    } else {
      throw Exception('Gagal mengambil data Admin (Status: ${response.statusCode})');
    }
  }

  // Mengambil satu data Admin berdasarkan ID
  Future<Admin> getAdmin(int id, {List<Admin>? currentAdmins}) async {
    if (currentAdmins != null) {
      for (final admin in currentAdmins) {
        if (admin.id == id) return admin;
      }
    }

    final response = await http.get(Uri.parse('$baseUrl/1'));
    if (response.statusCode == 200) {
      final map = Map<String, dynamic>.from(jsonDecode(response.body) as Map<String, dynamic>);
      map['id'] = id;
      map['department'] = 'Information Systems';
      return Admin.fromJson(map);
    } else {
      throw Exception('Admin dengan ID $id tidak ditemukan (Status: ${response.statusCode})');
    }
  }

  // Menghapus data Admin berdasarkan ID
  Future<void> deleteAdmin(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/1'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus Admin ID $id (Status: ${response.statusCode})');
    }
  }
}