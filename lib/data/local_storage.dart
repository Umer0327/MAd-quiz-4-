import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity.dart';

class LocalStorage {
  static const _keyRecent = 'recent_activities';
  final SharedPreferences prefs;
  final Directory appDir;

  LocalStorage._(this.prefs, this.appDir);

  static Future<LocalStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    final dir = await getApplicationDocumentsDirectory();
    return LocalStorage._(prefs, dir);
  }

  Future<String> saveImageFile(File file) async {
    final bytes = await file.readAsBytes();
    final name = DateTime.now().millisecondsSinceEpoch.toString() + '_' + file.path.split(Platform.pathSeparator).last;
    final dest = File('${appDir.path}${Platform.pathSeparator}name');
    await dest.writeAsBytes(bytes);
    return dest.path;
  }

  Future<void> saveRecentActivities(List<Activity> activities) async {
    final list = activities.map((a) => a.toJson()).toList();
    await prefs.setString(_keyRecent, json.encode(list));
  }

  List<Activity> loadRecentActivities() {
    final s = prefs.getString(_keyRecent);
    if (s == null) return [];
    final list = json.decode(s) as List;
    return list.map((e) => Activity.fromJson(e as Map<String, dynamic>)).toList();
  }
}
