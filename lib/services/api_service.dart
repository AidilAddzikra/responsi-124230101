import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:responsi/models/amibo.dart';
//import '../models/amiibo.dart';

class ApiService extends ChangeNotifier {
  static const String _base = 'https://api.spaceflightnewsapi.net/v4/articles/';

  bool loading = false;
  List<Results> items = [];

  Future<void> fetchAll() async {
    loading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse(_base));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['results'] as List;
        items = data.map((e) => Results.fromJson(e)).toList();
      } else {
        print('Failed to load data. Status code: \${res.statusCode}');
      }
    } catch (e) {
      print('Error occurred while fetching data: \$e');
    }
    loading = false;
    notifyListeners();
  }

  Future<List<Results>> search(String q) async {
    if (q.trim().isEmpty) return items;
    return items.where((a) => a.title.toLowerCase().contains(q.toLowerCase())).toList();
  }
}
