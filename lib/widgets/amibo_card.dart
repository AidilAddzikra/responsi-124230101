import 'package:flutter/material.dart';
import 'package:responsi/models/amibo.dart';
//import '../models/amiibo.dart';

class ResultsCard extends StatelessWidget {
  final Results results;
  final VoidCallback onTap;
  final Widget trailing;

  const ResultsCard({required this.results, required this.onTap, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(results.imageurl, width: 56, height: 56, fit: BoxFit.cover)),
        title: Text(results.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(results.newssite),
        trailing: trailing,
      ),
    );
  }
}