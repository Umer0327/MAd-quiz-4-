import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/activity.dart';
import '../repositories/activity_repository.dart';

class ActivityProvider extends ChangeNotifier {
  final ActivityRepository repository;
  List<Activity> _activities = [];
  List<Activity> get activities => _activities;
  bool loading = false;

  ActivityProvider({required this.repository}) {
    _activities = repository.loadRecentLocal();
  }

  Future<Position> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  /// Public helper to get current GPS position (UI can call before camera capture)
  Future<Position> getCurrentPosition() => _getCurrentLocation();

  /// Log using an already-captured image file. This will get current location,
  /// upload to remote API and update local cache.
  Future<void> logWithImage(File imageFile) async {
    loading = true;
    notifyListeners();
    try {
      final pos = await _getCurrentLocation();

      final activity = Activity(
          latitude: pos.latitude,
          longitude: pos.longitude,
          timestamp: DateTime.now(),
          imagePath: imageFile.path);

      final created = await repository.createAndSync(activity, imageFile);

      _activities = [created, ..._activities];
      if (_activities.length > 5) _activities.removeRange(5, _activities.length);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFromApi() async {
    loading = true;
    notifyListeners();
    try {
      _activities = await repository.fetchAll();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteActivity(String remoteId) async {
    await repository.deleteRemote(remoteId);
    _activities.removeWhere((a) => a.remoteId == remoteId || a.id == remoteId);
    notifyListeners();
  }

  List<Activity> search(String query) {
    final q = query.toLowerCase();
    return _activities.where((a) {
      return a.timestamp.toIso8601String().toLowerCase().contains(q) ||
          a.remoteId?.toLowerCase().contains(q) == true ||
          a.id?.toLowerCase().contains(q) == true;
    }).toList();
  }
}
