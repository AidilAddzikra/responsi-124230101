//Rubah ini untuk ganti API
class Results {
  final int id;
  final String title;
  final String newssite;
  final String publishedat;
  final String url;
  final String imageurl;
  final String summary;

  var result_published_at;

  Results({required this.id, required this.title, required this.newssite, required this.publishedat, required this.url, required this.imageurl, required this.summary});

  factory Results.fromJson(Map<String, dynamic> json) => Results(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        newssite: json['news_site'] ?? '',
        publishedat: json['published_at'] ?? '',
        url: json['url'] ?? '',
        imageurl: json['image_url'] ?? '',
        summary: json['summary'] ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'news_site': newssite, 'published_at': publishedat, 'url': url, 'image_url': imageurl, 'summary': summary};
}