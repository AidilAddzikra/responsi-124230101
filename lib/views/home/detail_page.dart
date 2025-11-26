import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:responsi/models/amibo.dart';
import '../../models/favorite.dart';
import '../../services/hive_service.dart';
import '../../theme/app_theme.dart';

class DetailPage extends StatefulWidget {
  final Results results;
  const DetailPage({required this.results});

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    final favBox = Hive.box<FavoriteModel>('favorites');
    final isFav = favBox.values.any((f) => f.id == widget.results.id);

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F9),

      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        title: Text(
          widget.results.title,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.yellow : Colors.white,
              size: 28,
            ),
            onPressed: () async {
              if (isFav) {
                final index = favBox.values
                    .toList()
                    .indexWhere((f) => f.id == widget.results.id);
                if (index != -1) await HiveService.deleteFavoriteAt(index);
              } else {
                await HiveService.addFavorite(
                  FavoriteModel(
                    id: widget.results.id,
                    title: widget.results.title,
                    newssite: widget.results.newssite,
                    imageurl: widget.results.imageurl,
                    publishedat: widget.results.publishedat,
                    summary: widget.results.summary,
                    url: widget.results.url,
                  ),
                );
              }
              setState(() {});
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ==========================
            // IMAGE CARD
            // ==========================
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.results.imageurl,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ==========================
            // DETAIL CARD
            // ==========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                    color: Colors.black.withOpacity(0.07),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Result Details",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _detailRow("Judul", widget.results.title),
                  const SizedBox(height: 10),
                  _detailRow("News Site", widget.results.newssite),
                  const SizedBox(height: 10),
                  _detailRow("Published At", widget.results.publishedat),
                  const SizedBox(height: 10),
                  _detailRow("Summary", widget.results.summary),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ==========================
  // SMALL DETAIL ROW WIDGET
  // ==========================
  Widget _detailRow(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}
