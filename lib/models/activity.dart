import 'dart:convert';

class Activity {
  String? id; // local UUID or server id
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? imagePath; // local file path (optional)
  final String? imageUrl; // remote image URL (optional)
  final String? remoteId; // optional server id

  Activity({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.imagePath,
    this.imageUrl,
    this.remoteId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': timestamp.toIso8601String(),
        'imagePath': imagePath,
        'imageUrl': imageUrl,
        'remoteId': remoteId,
      };

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
        id: json['id'] as String?,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
        imagePath: json['imagePath'] as String?,
        imageUrl: json['imageUrl'] as String?,
        remoteId: json['id'] as String? ?? json['remoteId'] as String?,
      );

  String encode() => json.encode(toJson());

  static Activity decode(String jsonStr) => Activity.fromJson(json.decode(jsonStr));
}
