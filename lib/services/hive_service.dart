import 'package:hive/hive.dart';
import '../models/user.dart';
import '../models/favorite.dart';

class HiveService {
  static Box<UserModel> users() => Hive.box<UserModel>('users');
  static Box<FavoriteModel> favs() => Hive.box<FavoriteModel>('favorites');

  static Future<void> register(UserModel u) async {
    await users().add(u);
  }

  static UserModel? login(String username, String password) {
    for (var u in users().values) {
      if (u.username == username && u.password == password) return u;
    }
    return null;
  }

  static Future<void> addFavorite(FavoriteModel f) async => await favs().add(f);
  static Future<void> deleteFavoriteAt(int index) async => await favs().deleteAt(index);
}