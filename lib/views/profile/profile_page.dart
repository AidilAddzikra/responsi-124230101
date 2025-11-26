import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user.dart';

class ProfilePage extends StatefulWidget {
  final UserModel user;
  const ProfilePage({required this.user});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? photo;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.user.profileImage != null && !widget.user.profileImage!.startsWith('assets/')) photo = File(widget.user.profileImage!);
  }

  Future<void> _change(ImageSource s) async {
    final p = await picker.pickImage(source: s, maxWidth: 800);
    if (p == null) return;
    setState(() => photo = File(p.path));
    widget.user.profileImage = p.path;
    widget.user.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          GestureDetector(
            onTap: () => showModalBottomSheet(context: context, builder: (_) => SafeArea(child: Wrap(children: [ListTile(leading: const Icon(Icons.camera), title: const Text('Kamera'), onTap: () { Navigator.pop(context); _change(ImageSource.camera); },), ListTile(leading: const Icon(Icons.photo), title: const Text('Galeri'), onTap: () { Navigator.pop(context); _change(ImageSource.gallery); },)]))),
            child: CircleAvatar(radius: 56, backgroundImage: photo != null ? FileImage(photo!) : (widget.user.profileImage != null ? AssetImage(widget.user.profileImage!) as ImageProvider : const AssetImage('assets/avatar_default.png'))),
          ),
          const SizedBox(height: 12),
          Text('Nama: ${widget.user.name}'),
          Text('NIM: ${widget.user.nim}'),
          Text('Akun: ${widget.user.username}'),
          const Divider(),
          const Text('Kelas = Praktikum PAM SI-D'),
          const Text('Program Studi = Sistem Informasi'),
          const Text('Jurusan = Informatika'),
          const Text('Fakultas = Teknik Industri'),
        ]),
      ),
    );
  }
}