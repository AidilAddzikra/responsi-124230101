import 'dart:io';
import 'package:flutter/material.dart';
import 'package:responsi/models/amibo.dart';
import 'package:responsi/widgets/amibo_card.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';

import '../../services/api_service.dart';
import '../auth/login_page.dart';
import '../../models/favorite.dart';
import '../../services/hive_service.dart';
import '../../models/user.dart';
import '../profile/profile_page.dart';
import 'detail_page.dart';
import 'favorite_page.dart';
import '../../theme/app_theme.dart';

class HomePage extends StatefulWidget {
  final UserModel user;
  const HomePage({required this.user});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;
  TextEditingController _search = TextEditingController();
  List<Results> display = [];

  @override
  void initState() {
    super.initState();
    final api = Provider.of<ApiService>(context, listen: false);
    api.fetchAll().then((_) {
      setState(() => display = api.items);
    });
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context);

    final pages = [
      _buildHome(api),
      FavoritePage(),
      ProfilePage(user: widget.user),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: pages[idx],
      bottomNavigationBar: _buildWaveNavBar(),
    );
  }

  // ======================================================
  // ================ WAVE NAVIGATION BAR =================
  // ======================================================
  Widget _buildWaveNavBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          )
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Wave Background Effect
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutQuad,
            left: idx * MediaQuery.of(context).size.width / 3,
            child: Container(
              width: MediaQuery.of(context).size.width / 3,
              height: 70,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _waveItem(Icons.home, 0),
              _waveItem(Icons.favorite, 1),
              _waveItem(Icons.person, 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _waveItem(IconData icon, int index) {
    final bool selected = idx == index;

    return GestureDetector(
      onTap: () => setState(() => idx = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              height: selected ? 32 : 26,
              child: Icon(
                icon,
                color: selected ? AppTheme.primaryBlue : Colors.grey,
                size: selected ? 32 : 24,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: selected ? 13 : 11,
                color: selected ? AppTheme.primaryBlue : Colors.grey,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
              child: Text(
                index == 0
                    ? "Home"
                    : index == 1
                        ? "Favorite"
                        : "Profile",
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // ======================= HOME =========================
  // ======================================================
  Widget _buildHome(ApiService api) {
    return SafeArea(
      child: Column(
        children: [
          // HEADER — Kotak, Tanpa Lengkungan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlue,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: widget.user.profileImage != null
                      ? (widget.user.profileImage!.startsWith('assets/')
                          ? AssetImage(widget.user.profileImage!)
                              as ImageProvider
                          : FileImage(File(widget.user.profileImage!)))
                      : const AssetImage('assets/avatar_default.png'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Halo, ${widget.user.name}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                ),
              ],
            ),
          ),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: _search,
              onChanged: (v) async {
                final res = await Provider.of<ApiService>(context, listen: false)
                    .search(v);
                setState(() => display = res);
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: AppTheme.accent),
                hintText: 'Cari berita...',
                filled: true,
                fillColor: Colors.white,
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      const BorderSide(color: AppTheme.accent, width: 2.0),
                  borderRadius: BorderRadius.circular(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppTheme.accent.withOpacity(0.7),
                    width: 1.4,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // LIST AMIIBO
          Expanded(
            child: api.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: display.length,
                    padding: const EdgeInsets.only(bottom: 14),
                    itemBuilder: (_, i) {
                      final it = display[i];
                      final favBox = Hive.box<FavoriteModel>('favorites');
                      final isFav =
                          favBox.values.any((f) => f.id == it.id);

                      return ResultsCard(
                        results: it,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(results: it),
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey,
                          ),
                          onPressed: () async {
                            if (isFav) {
                              final index = favBox.values
                                  .toList()
                                  .indexWhere((f) => f.id == it.id);
                              if (index != -1) {
                                await HiveService.deleteFavoriteAt(index);
                              }
                            } else {
                              await HiveService.addFavorite(
                                FavoriteModel(
                                  id: it.id,
                                  title: it.title,
                                  newssite: it.newssite,
                                  publishedat: it.publishedat,
                                  url: it.url,
                                  imageurl: it.imageurl,
                                  summary: it.summary,
                                ),
                              );
                            }
                            setState(() {});
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}