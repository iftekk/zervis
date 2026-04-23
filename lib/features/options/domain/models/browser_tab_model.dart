import 'dart:convert';

class BrowserTabModel {
  final String id;
  final String url;
  final String title;

  BrowserTabModel({
    required this.id,
    required this.url,
    this.title = 'New Tab',
  });

  BrowserTabModel copyWith({
    String? url,
    String? title,
  }) {
    return BrowserTabModel(
      id: id,
      url: url ?? this.url,
      title: title ?? this.title,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'title': title,
      };

  factory BrowserTabModel.fromJson(Map<String, dynamic> json) => BrowserTabModel(
        id: json['id'],
        url: json['url'],
        title: json['title'] ?? 'New Tab',
      );

  static String encode(List<BrowserTabModel> tabs) =>
      jsonEncode(tabs.map((t) => t.toJson()).toList());

  static List<BrowserTabModel> decode(String source) =>
      (jsonDecode(source) as List).map((t) => BrowserTabModel.fromJson(t)).toList();
}
