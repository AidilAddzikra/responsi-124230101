import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/hive_service.dart';
import '../../models/user.dart';
import '../../utils/validators.dart';
//import '../../theme/app_theme.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _nim = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _repass = TextEditingController();
  File? _photo;
  final picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          GestureDetector(
            onTap: _showPicker,
            child: CircleAvatar(radius: 56, backgroundImage: _photo != null ? FileImage(_photo!) : const AssetImage('assets/avatar_default.png') as ImageProvider, child: _photo == null ? const Icon(Icons.camera_alt, color: Colors.white) : null),
          ),
          const SizedBox(height: 12),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _nim, decoration: const InputDecoration(labelText: 'NIM', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _username, decoration: const InputDecoration(labelText: 'Akun', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _repass, obscureText: true, decoration: const InputDecoration(labelText: 'Masukkan ulang password', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _register, child: const Text('Daftar'))
        ]),
      ),
    );
  }

  void _showPicker() {
    showModalBottomSheet(context: context, builder: (_) => SafeArea(child: Wrap(children: [ListTile(leading: const Icon(Icons.camera), title: const Text('Kamera'), onTap: () { Navigator.pop(context); _pick(ImageSource.camera); },), ListTile(leading: const Icon(Icons.photo), title: const Text('Galeri'), onTap: () { Navigator.pop(context); _pick(ImageSource.gallery); },)])));
  }

  Future<void> _pick(ImageSource s) async {
    final p = await picker.pickImage(source: s, maxWidth: 800);
    if (p == null) return;
    setState(() => _photo = File(p.path));
  }

  void _register() async {
    final v1 = Validators.notEmpty(_name.text, 'Nama');
    final v2 = Validators.notEmpty(_nim.text, 'NIM');
    final v3 = Validators.notEmpty(_username.text, 'Akun');
    final v4 = Validators.notEmpty(_password.text, 'Password');

    if (v1 != null || v2 != null || v3 != null || v4 != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v1 ?? v2 ?? v3 ?? v4 ?? '')));
      return;
    }

    if (_password.text != _repass.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password tidak sesuai')));
      return;
    }

    // Save photo to local path – simplified: store path directly (on real app you might copy to app dir)
    final user = UserModel(name: _name.text.trim(), nim: _nim.text.trim(), username: _username.text.trim(), password: _password.text.trim(), profileImage: _photo?.path ?? 'assets/avatar_default.png');
    await HiveService.register(user);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registrasi berhasil')));
    Navigator.pop(context);
  }
}