import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../providers/auth_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({Key? key}) : super(key: key);

  @override
  _UserManagementScreenState createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = Provider.of<AuthProvider>(context, listen: false).token;
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/users'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        setState(() {
          _users = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['detail'] ?? 'Gagal mengambil data user');
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _saveUser({
    required Map<String, dynamic> userData,
    int? id,
  }) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    final isEdit = id != null;
    final url = isEdit
        ? '${ApiConfig.baseUrl}/users/$id'
        : '${ApiConfig.baseUrl}/users';

    try {
      final response = await (isEdit
          ? http.put(Uri.parse(url), headers: ApiConfig.getHeaders(token), body: jsonEncode(userData))
          : http.post(Uri.parse(url), headers: ApiConfig.getHeaders(token), body: jsonEncode(userData)));

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        _fetchUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'User diperbarui' : 'User ditambahkan'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception(responseData['detail'] ?? 'Gagal menyimpan data');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _deleteUser(int id) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/users/$id'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        _fetchUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User berhasil dihapus'), backgroundColor: Colors.green),
        );
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['detail'] ?? 'Gagal menghapus user');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showUserDialog([Map<String, dynamic>? user]) {
    final isEdit = user != null;
    final usernameController = TextEditingController(text: user?['username'] ?? '');
    final namaLengkapController = TextEditingController(text: user?['nama_lengkap'] ?? '');
    final passwordController = TextEditingController();
    String selectedRole = user?['role'] ?? 'teknisi';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Ubah Data User' : 'Tambah User Baru',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isEdit) ...[
                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      labelStyle: GoogleFonts.outfit(),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                ],
                TextField(
                  controller: namaLengkapController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    labelStyle: GoogleFonts.outfit(),
                  ),
                ),
                const SizedBox(height: 16.0),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    labelStyle: GoogleFonts.outfit(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'teknisi', child: Text('Teknisi')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) selectedRole = val;
                  },
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: GoogleFonts.outfit(),
                    hintText: isEdit ? '(Kosongkan jika tidak diubah)' : 'Password minimal 6 karakter',
                    hintStyle: GoogleFonts.outfit(fontSize: 11.0, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: GoogleFonts.outfit(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (namaLengkapController.text.trim().isEmpty ||
                    (!isEdit && usernameController.text.trim().isEmpty) ||
                    (!isEdit && passwordController.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi')),
                  );
                  return;
                }

                final body = <String, dynamic>{
                  'nama_lengkap': namaLengkapController.text.trim(),
                  'role': selectedRole,
                };
                if (!isEdit) {
                  body['username'] = usernameController.text.trim();
                  body['password'] = passwordController.text;
                } else if (passwordController.text.isNotEmpty) {
                  body['password'] = passwordController.text;
                }

                Navigator.of(context).pop();
                _saveUser(userData: body, id: user?['id']);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A11CB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Simpan', style: GoogleFonts.outfit(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Hapus', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Text('Apakah Anda yakin ingin menghapus user ini?', style: GoogleFonts.outfit()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: GoogleFonts.outfit(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteUser(id);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: Text('Hapus', style: GoogleFonts.outfit(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Kelola User',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchUsers,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A11CB)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 60.0, color: Colors.redAccent),
                        const SizedBox(height: 16.0),
                        Text(
                          'Gagal memuat user',
                          style: GoogleFonts.outfit(fontSize: 18.0, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        Text(_error!, textAlign: TextAlign.center, style: GoogleFonts.outfit(color: Colors.white54)),
                        const SizedBox(height: 24.0),
                        ElevatedButton(
                          onPressed: _fetchUsers,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB)),
                          child: Text('Segarkan', style: GoogleFonts.outfit(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final u = _users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
                      color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                      elevation: 2.0,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                        leading: CircleAvatar(
                          radius: 24.0,
                          backgroundColor: u['role'] == 'admin'
                              ? const Color(0xFF6A11CB).withOpacity(0.12)
                              : Colors.teal.withOpacity(0.12),
                          child: Icon(
                            u['role'] == 'admin' ? Icons.security_rounded : Icons.person_rounded,
                            color: u['role'] == 'admin' ? const Color(0xFF6A11CB) : Colors.teal,
                          ),
                        ),
                        title: Text(
                          u['nama_lengkap'],
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16.0),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4.0),
                            Text('@${u['username']}', style: GoogleFonts.outfit(fontSize: 13.0, color: Colors.grey)),
                            Text('Role: ${u['role']}', style: GoogleFonts.outfit(fontSize: 13.0, color: Colors.grey)),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                              onPressed: () => _showUserDialog(u),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                              onPressed: () => _confirmDelete(u['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserDialog(),
        backgroundColor: const Color(0xFF6A11CB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
