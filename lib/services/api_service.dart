import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  static int userIdFromN(int n) => 1000 + n;

  // GET: Mengambil daftar User
  Future<List<User>> getUsers({int? nimLastThree}) async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      final users = data.map((item) => User.fromJson(item as Map<String, dynamic>)).toList();

      if (nimLastThree != null) {
        final customId = userIdFromN(nimLastThree);
        final exists = users.any((u) => u.id == customId);
        if (!exists) {
          users.insert(
            0,
            User(
              id: customId,
              name: 'User NIM $nimLastThree',
              email: 'user$nimLastThree@kampus.ac.id',
              city: 'Bekasi',
            ),
          );
        }
      }
      return users;
    } else {
      throw Exception('Gagal mengambil data User (Status: ${response.statusCode})');
    }
  }

  // GET by ID: Mengambil detail satu User berdasarkan ID
  Future<User> getUserById(int id, {List<User>? fallbackList}) async {
    if (fallbackList != null) {
      for (final u in fallbackList) {
        if (u.id == id) return u;
      }
    }

    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('User dengan ID $id tidak ditemukan (Status: ${response.statusCode})');
    }
  }

  // POST: Menambahkan User baru berdasarkan ID dari NIM (1000 + N)
  Future<User> createUser({
    required int nimLastThree,
    required String name,
    required String email,
    required String city,
  }) async {
    final newId = userIdFromN(nimLastThree);
    final payload = User(id: newId, name: name, email: email, city: city);

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(payload.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return payload;
    } else {
      throw Exception('Gagal menambah User (Status: ${response.statusCode})');
    }
  }

  // PUT: Memperbarui nama dan email User
  Future<User> updateUserPut({
    required User currentUser,
    required String name,
    required String email,
  }) async {
    final updated = User(
      id: currentUser.id,
      name: name,
      email: email,
      city: currentUser.city,
    );

    final response = await http.put(
      Uri.parse('$baseUrl/${currentUser.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(updated.toJson()),
    );

    if (response.statusCode == 200) {
      return updated;
    } else {
      throw Exception('Gagal memperbarui User dengan PUT (Status: ${response.statusCode})');
    }
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks " - Flutter Developer"
  Future<User> patchUserFlutterDev(User currentUser) async {
    const suffix = ' - Flutter Developer';
    final patchedName = currentUser.name.endsWith(suffix)
        ? currentUser.name
        : '${currentUser.name}$suffix';

    final response = await http.patch(
      Uri.parse('$baseUrl/${currentUser.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'name': patchedName}),
    );

    if (response.statusCode == 200) {
      return User(
        id: currentUser.id,
        name: patchedName,
        email: currentUser.email,
        city: currentUser.city,
      );
    } else {
      throw Exception('Gagal melakukan PATCH User (Status: ${response.statusCode})');
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  Future<void> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus User ID $id (Status: ${response.statusCode})');
    }
  }
}