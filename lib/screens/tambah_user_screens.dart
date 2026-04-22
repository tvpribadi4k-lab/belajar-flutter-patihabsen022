import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../helper/database_helper.dart';

class TambahUserScreen extends StatefulWidget {
  final UserModel? user; // null = mode tambah, tidak null = mode edit

  const TambahUserScreen({super.key, this.user});

  @override
  State<TambahUserScreen> createState() => _TambahUserScreenState();
}

class _TambahUserScreenState extends State<TambahUserScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Cek apakah sedang dalam mode edit atau tambah
  bool get _isEditMode => widget.user != null;

  @override
  void initState() {
    super.initState();
    // Jika edit mode, isi form dengan data user yang ada
    if (_isEditMode) {
      _nameController.text = widget.user!.name;
      _ageController.text = widget.user!.age.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  // Simpan user (tambah baru atau update)
  Future<void> _simpanUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final age = int.parse(_ageController.text.trim());

    if (_isEditMode) {
      // UPDATE user yang sudah ada
      final updatedUser = UserModel(
        id: widget.user!.id,
        name: name,
        age: age,
      );
      await DatabaseHelper.instance.updateUser(updatedUser);
    } else {
      // CREATE user baru
      final newUser = UserModel(name: name, age: age);
      await DatabaseHelper.instance.createUser(newUser);
    }

    setState(() => _isLoading = false);

    // Kembali ke halaman sebelumnya dan kasih tahu bahwa ada perubahan data
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Handle bar ──────────────────────────────────────────────────
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // ── Judul ───────────────────────────────────────────────────────
            Text(
              _isEditMode ? 'Edit User' : 'Tambah User',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 24),

            // ── Input Name ──────────────────────────────────────────────────
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(color: Color(0xFF9A9AB0)),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFDDDDE0)),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF6C63FF)),
                ),
                errorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF1A1A2E),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Input Age ───────────────────────────────────────────────────
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Age',
                labelStyle: TextStyle(color: Color(0xFF9A9AB0)),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFDDDDE0)),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF6C63FF)),
                ),
                errorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF1A1A2E),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Age tidak boleh kosong';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null) return 'Age harus berupa angka';
                if (parsed <= 0) return 'Age harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 32),

            // ── Tombol TAMBAH / SIMPAN ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFB0AADE),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _isEditMode ? 'SIMPAN' : 'TAMBAH',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Tombol Tutup (X) ─────────────────────────────────────────────
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEEF5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: Color(0xFF6A6A8A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
