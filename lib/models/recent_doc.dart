import 'dart:convert';

class RecentDoc {
  final String path;
  final String name;
  final DateTime lastOpened;

  RecentDoc({
    required this.path,
    required this.name,
    required this.lastOpened,
  });

  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'name': name,
      'lastOpened': lastOpened.toIso8601String(),
    };
  }

  factory RecentDoc.fromMap(Map<String, dynamic> map) {
    return RecentDoc(
      path: map['path'],
      name: map['name'],
      lastOpened: DateTime.parse(map['lastOpened']),
    );
  }

  String toJson() => json.encode(toMap());

  factory RecentDoc.fromJson(String source) =>
      RecentDoc.fromMap(json.decode(source));
}