import 'dart:io';
import '../data/remote_api.dart';
import '../data/local_storage.dart';
import '../models/activity.dart';

class ActivityRepository {
  final RemoteApi remoteApi;
  final LocalStorage localStorage;

  ActivityRepository({required this.remoteApi, required this.localStorage});

  Future<Activity> createAndSync(Activity activity, File imageFile) async {
    // create remotely
    final created = await remoteApi.createActivity(activity, imageFile);

    // preserve local imagePath (so UI can show local file immediately) while
    // also keeping remote id and imageUrl returned by server
    final synced = Activity(
      id: activity.id,
      latitude: created.latitude,
      longitude: created.longitude,
      timestamp: created.timestamp,
      imagePath: imageFile.path,
      imageUrl: created.imageUrl,
      remoteId: created.remoteId ?? created.id,
    );

    // keep local recent cache
    final cached = localStorage.loadRecentActivities();
    final toStore = [synced, ...cached];
    if (toStore.length > 5) toStore.removeRange(5, toStore.length);
    await localStorage.saveRecentActivities(toStore);
    return synced;
  }

  Future<List<Activity>> fetchAll() async {
    return remoteApi.fetchActivities();
  }

  Future<void> deleteRemote(String remoteId) async {
    await remoteApi.deleteActivity(remoteId);
  }

  List<Activity> loadRecentLocal() => localStorage.loadRecentActivities();
}
