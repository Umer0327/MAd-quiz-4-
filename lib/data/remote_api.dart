import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/activity.dart';

class RemoteApi {
  final String baseUrl;
  RemoteApi({required this.baseUrl});

  Future<List<Activity>> fetchActivities() async {
    final uri = Uri.parse('$baseUrl/activities');
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final list = json.decode(resp.body) as List;
      return list.map((e) => Activity.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch activities: ${resp.statusCode}');
  }

  Future<Activity> createActivity(Activity activity, File imageFile) async {
    final uri = Uri.parse('$baseUrl/activities');
    final request = http.MultipartRequest('POST', uri);
    request.fields['latitude'] = activity.latitude.toString();
    request.fields['longitude'] = activity.longitude.toString();
    request.fields['timestamp'] = activity.timestamp.toIso8601String();
    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode == 201 || resp.statusCode == 200) {
      final jsonMap = json.decode(resp.body) as Map<String, dynamic>;
      // server returns created activity with `id` and `imageUrl`
      return Activity.fromJson(jsonMap);
    }
    throw Exception('Failed to create activity: ${resp.statusCode} ${resp.body}');
  }

  Future<void> deleteActivity(String remoteId) async {
    final uri = Uri.parse('$baseUrl/activities/$remoteId');
    final resp = await http.delete(uri);
    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to delete activity: ${resp.statusCode}');
    }
  }
}
