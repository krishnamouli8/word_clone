import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_clone/models/recent_doc.dart';
import 'dart:convert';

class StorageService {
  static const String _recentDocsKey = 'recentDocs';

  Future<List<RecentDoc>> getRecentDocs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_recentDocsKey);
    
    if (jsonString == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => RecentDoc.fromMap(item)).toList();
    } catch (e) {
      print('Error loading recent docs: $e');
      return [];
    }
  }

  Future<void> addToRecent(String path, String name) async {
    final prefs = await SharedPreferences.getInstance();
    List<RecentDoc> current = await getRecentDocs();

    // Remove existing if present to move to top
    current.removeWhere((doc) => doc.path == path);

    // Add new
    current.insert(0, RecentDoc(
      path: path,
      name: name,
      lastOpened: DateTime.now(),
    ));

    // Keep only last 10
    if (current.length > 10) {
      current = current.sublist(0, 10);
    }

    final String encoded = jsonEncode(current.map((e) => e.toMap()).toList());
    await prefs.setString(_recentDocsKey, encoded);
  }
}