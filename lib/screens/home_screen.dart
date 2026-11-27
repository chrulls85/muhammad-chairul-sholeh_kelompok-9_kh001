import 'package:flutter/material.dart';
import '../models/admin.dart';
import '../models/user.dart';
import '../services/admin_service.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final AdminService _adminService = AdminService();

  final TextEditingController _nimController = TextEditingController(text: '211');
  final TextEditingController _searchIdController = TextEditingController();

  int _selectedTabIndex = 0;
  bool _isLoading = false;
  List<User> _users = [];
  List<Admin> _admins = [];

  int get _nimN {
    final parsed = int.tryParse(_nimController.text.trim());
    if (parsed == null || parsed < 0) return 211;
    return parsed % 1000;
  }

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _nimController.dispose();
    _searchIdController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      final n = _nimN;
      final results = await Future.wait([
        _apiService.getUsers(nimLastThree: n),
        _adminService.getAdmins(nimLastThree: n),
      ]);
      if (!mounted) return;
      setState(() {
        _users = results[0] as List<User>;
        _admins = results[1] as List<Admin>;
      });
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showCreateUserDialog() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Bekasi');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tambah User (ID: ${1000 + _nimN})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama User'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: 'Kota (City)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (confirmed == true && nameCtrl.text.trim().isNotEmpty) {
      try {
        final created = await _apiService.createUser(
          nimLastThree: _nimN,
          name: nameCtrl.text.trim(),
          email: emailCtrl.text.trim().isEmpty ? 'user${_nimN}@mail.com' : emailCtrl.text.trim(),
          city: cityCtrl.text.trim().isEmpty ? 'Bekasi' : cityCtrl.text.trim(),
        );
        setState(() {
          _users.removeWhere((u) => u.id == created.id);
          _users.insert(0, created);
        });
        _showSnack('User ID ${created.id} ditambahkan via POST');
      } catch (e) {
        _showSnack(e.toString(), isError: true);
      }
    }
  }

  Future<void> _showEditUserPutDialog(User user) async {
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit User ID ${user.id} (PUT)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Baru'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email Baru'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Update (PUT)')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final updated = await _apiService.updateUserPut(
          currentUser: user,
          name: nameCtrl.text.trim().isEmpty ? user.name : nameCtrl.text.trim(),
          email: emailCtrl.text.trim().isEmpty ? user.email : emailCtrl.text.trim(),
        );
        setState(() {
          final idx = _users.indexWhere((u) => u.id == user.id);
          if (idx != -1) _users[idx] = updated;
        });
        _showSnack('User ID ${user.id} diperbarui via PUT');
      } catch (e) {
        _showSnack(e.toString(), isError: true);
      }
    }
  }

  Future<void> _handlePatchUser(User user) async {
    try {
      final patched = await _apiService.patchUserFlutterDev(user);
      setState(() {
        final idx = _users.indexWhere((u) => u.id == user.id);
        if (idx != -1) _users[idx] = patched;
      });
      _showSnack('PATCH berhasil: ${patched.name}');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  Future<void> _handleDeleteUser(User user) async {
    try {
      await _apiService.deleteUser(user.id);
      setState(() => _users.removeWhere((u) => u.id == user.id));
      _showSnack('User ID ${user.id} dihapus via DELETE');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  Future<void> _handleDeleteAdmin(Admin admin) async {
    try {
      await _adminService.deleteAdmin(admin.id);
      setState(() => _admins.removeWhere((a) => a.id == admin.id));
      _showSnack('Admin ID ${admin.id} berhasil dihapus');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  Future<void> _openDetailById(int id) async {
    try {
      if (_selectedTabIndex == 0) {
        final user = await _apiService.getUserById(id, fallbackList: _users);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Detail User'),
            content: Text(
              'ID: ${user.id}\nNama: ${user.name}\nEmail: ${user.email}\nKota: ${user.city}',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
            ],
          ),
        );
      } else {
        final admin = await _adminService.getAdmin(id, currentAdmins: _admins);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Detail Admin'),
            content: Text(
              'ID: ${admin.id}\nNama: ${admin.name}\nEmail: ${admin.email}\nDepartemen: ${admin.department}',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
            ],
          ),
        );
      }
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen User & Admin'),
        actions: [
          IconButton(
            onPressed: _loadAllData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Data (GET)',
          ),
        ],
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton.extended(
        onPressed: _showCreateUserDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah User'),
      )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nimController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '3 Digit Terakhir NIM (N)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _loadAllData(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _loadAllData,
                          child: const Text('Terapkan N'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'ID User: ${1000 + _nimN}  |  ID Admin: ${2000 + _nimN}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchIdController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: _selectedTabIndex == 0
                                  ? 'Cari Detail User by ID'
                                  : 'Cari Detail Admin by ID',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () {
                            final id = int.tryParse(_searchIdController.text.trim());
                            if (id == null) {
                              _showSnack('Masukkan ID angka yang valid', isError: true);
                              return;
                            }
                            _openDetailById(id);
                          },
                          child: const Text('Detail'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Daftar User'), icon: Icon(Icons.people)),
              ButtonSegment(value: 1, label: Text('Daftar Admin'), icon: Icon(Icons.admin_panel_settings)),
            ],
            selected: {_selectedTabIndex},
            onSelectionChanged: (val) => setState(() => _selectedTabIndex = val.first),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _selectedTabIndex == 0
                ? _buildUserList()
                : _buildAdminList(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    if (_users.isEmpty) {
      return const Center(child: Text('Belum ada data User.'));
    }
    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _openDetailById(user.id),
            leading: CircleAvatar(child: Text('${user.id}')),
            title: Text(user.name),
            subtitle: Text('${user.email} • ${user.city}'),
            trailing: PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'detail') _openDetailById(user.id);
                if (action == 'put') _showEditUserPutDialog(user);
                if (action == 'patch') _handlePatchUser(user);
                if (action == 'delete') _handleDeleteUser(user);
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'detail', child: Text('Lihat Detail')),
                PopupMenuItem(value: 'put', child: Text('Edit Nama & Email (PUT)')),
                PopupMenuItem(value: 'patch', child: Text('Tambah "- Flutter Developer" (PATCH)')),
                PopupMenuItem(value: 'delete', child: Text('Hapus User (DELETE)')),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminList() {
    if (_admins.isEmpty) {
      return const Center(child: Text('Belum ada data Admin.'));
    }
    return ListView.builder(
      itemCount: _admins.length,
      itemBuilder: (context, index) {
        final admin = _admins[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _openDetailById(admin.id),
            leading: CircleAvatar(child: Text('${admin.id}')),
            title: Text(admin.name),
            subtitle: Text('${admin.email} • ${admin.department}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Hapus Admin',
              onPressed: () => _handleDeleteAdmin(admin),
            ),
          ),
        );
      },
    );
  }
}