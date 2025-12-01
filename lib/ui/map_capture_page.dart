import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import 'camera_capture_page.dart';

class MapCapturePage extends StatelessWidget {
  const MapCapturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivityProvider>(context);
    final recent = provider.activities;

    final center = recent.isNotEmpty
        ? LatLng(recent.first.latitude, recent.first.longitude)
        : const LatLng(20.5937, 78.9629); // fallback center

    final markers = recent
        .map((a) => Marker(
              markerId: MarkerId(a.id ?? a.remoteId ?? a.timestamp.toIso8601String()),
              position: LatLng(a.latitude, a.longitude),
            ))
        .toList();

    return Column(
      children: [
        Expanded(
          child: GoogleMap(
            initialCameraPosition: CameraPosition(target: center, zoom: 13),
            markers: markers.map((m) => Marker(markerId: m.markerId, position: m.position)).toSet(),
            myLocationEnabled: true,
            zoomControlsEnabled: true,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Capture & Log'),
                  onPressed: provider.loading
                      ? null
                      : () async {
                          // navigate to camera capture page and get image path
                          final imagePath = await Navigator.of(context).push<String>(
                              MaterialPageRoute(builder: (_) => const CameraCapturePage()));
                          if (imagePath != null && imagePath.isNotEmpty) {
                            await provider.logWithImage(File(imagePath));
                          }
                        },
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
