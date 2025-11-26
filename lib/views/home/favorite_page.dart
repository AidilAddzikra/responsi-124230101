import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:responsi/models/amibo.dart';
import '../../models/favorite.dart';
import '../../services/hive_service.dart';
import 'detail_page.dart';
import '../../theme/app_theme.dart';

class FavoritePage extends StatefulWidget {
  @override
  _FavoritePageState createState() => _FavoritePageState();
}

extension FavoriteExt on FavoriteModel {
  toResults() {
    return Results(
      id: id,
      title: title,
      newssite: newssite,
      publishedat: publishedat,
      url: url,
      imageurl: imageurl,
      summary: summary,
    );
  }
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  Widget build(BuildContext context) {
    final box = Hive.box<FavoriteModel>('favorites');

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F9),

      // 🔥 APP THEME COLOR FIXED HERE
      appBar: AppBar(
        title: const Text("Berita Favorit"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.primaryBlue,   // ← sesuai AppTheme
      ),

      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (_, Box<FavoriteModel> b, __) {
          if (b.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada favorite',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: b.length,
            itemBuilder: (_, i) {
              final f = b.getAt(i)!;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Slidable(
                  endActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: 0.25,
                    children: [
                      SlidableAction(
                        onPressed: (_) async {
                          await HiveService.deleteFavoriteAt(i);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Favorite dihapus")),
                          );
                        },
                        backgroundColor: Colors.red,
                        icon: Icons.delete,
                        label: "Hapus",
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(results: f.toResults()),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                            color: Colors.black.withOpacity(0.08),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                            child: Image.network(
                              f.imageurl,
                              width: 95,
                              height: 95,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    f.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    f.newssite,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: Icon(Icons.chevron_right,
                                size: 30, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
