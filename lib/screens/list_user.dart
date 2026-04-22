import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../helper/database_helper.dart';
import 'tambah_user_screens.dart';

class ListUserScreen extends StatefulWidget {
  const ListUserScreen({super.key});

  @override
  State<ListUserScreen> createState() => _ListUserScreenState();
}

class _ListUserScreenState extends State<ListUserScreen> {
  List<UserModel> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // Ambil semua user dari database
  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await DatabaseHelper.instance.getAllUsers();
    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  // Hapus user berdasarkan id
  Future<void> _deleteUser(int id) async {
    await DatabaseHelper.instance.deleteUser(id);
    await _loadUsers();
  }

  // Tampilkan dialog konfirmasi sebelum hapus
  void _showDeleteConfirmation(UserModel user) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Hapus',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          content: const Text(
            'Apakah anda yakin ingin menghapus user ini?',
            style: TextStyle(fontSize: 14, color: Color(0xFF4A4A6A)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF4A4A6A), fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteUser(user.id!);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: Color(0xFF6C63FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Navigasi ke halaman tambah/edit user
  void _navigateToForm({UserModel? user}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TambahUserScreen(user: user),
    );
    if (result == true) {
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0EFF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Text(
                'List User Data',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),

            // ── Daftar User ─────────────────────────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6C63FF),
                      ),
                    )
                  : _users.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada data user.\nTekan + untuk menambahkan.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF9A9AB0),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            return _buildUserCard(_users[index]);
                          },
                        ),
            ),
          ],
        ),
      ),

      // ── FAB Tambah User ───────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        backgroundColor: const Color(0xFFD5D0F5),
        elevation: 0,
        child: const Icon(
          Icons.add,
          color: Color(0xFF6C63FF),
          size: 28,
        ),
      ),
    );
  }

  // Widget card untuk setiap user
  Widget _buildUserCard(UserModel user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Info user
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Umur: ${user.age}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6A6A8A),
                    ),
                  ),
                ],
              ),
            ),

            // Tombol Edit
            GestureDetector(
              onTap: () => _navigateToForm(user: user),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: const Icon(
                  Icons.edit,
                  size: 20,
                  color: Color(0xFF3D3A6B),
                ),
              ),
            ),
            const SizedBox(width: 4),

            // Tombol Hapus
            GestureDetector(
              onTap: () => _showDeleteConfirmation(user),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: const Icon(
                  Icons.delete,
                  size: 20,
                  color: Color(0xFF3D3A6B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
