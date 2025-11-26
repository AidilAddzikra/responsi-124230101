import 'package:hive/hive.dart';
part 'favorite.g.dart';

@HiveType(typeId: 2)
class FavoriteModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String newssite;

  @HiveField(3)
  String publishedat;

  @HiveField(4)
  String url;

  @HiveField(5)
  String imageurl;

  @HiveField(6)
  String summary;
  FavoriteModel({
    required this.id,
    required this.title,
    required this.newssite,
    required this.publishedat,
    required this.url,
    required this.imageurl,
    required this.summary,
  });
}