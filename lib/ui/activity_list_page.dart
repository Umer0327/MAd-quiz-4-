import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});
  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivityProvider>(context);
    final list = _query.isEmpty ? provider.activities : provider.search(_query);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by date or id'),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: provider.loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () => provider.fetchFromApi(),
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final a = list[i];
                      return Dismissible(
                        key: Key(a.id ?? a.remoteId ?? i.toString()),
                        background: Container(color: Colors.red, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.delete, color: Colors.white)),
                        direction: DismissDirection.startToEnd,
                        onDismissed: (_) async {
                          if (a.remoteId != null) {
                            await provider.deleteActivity(a.remoteId!);
                          }
                        },
                        child: ListTile(
                            leading: a.imagePath != null && a.imagePath!.isNotEmpty
                              ? Image.file(File(a.imagePath!), width: 56, height: 56, fit: BoxFit.cover)
                              : (a.imageUrl != null
                                ? Image.network('${a.imageUrl}', width: 56, height: 56, fit: BoxFit.cover)
                                : null),
                          title: Text(a.timestamp.toLocal().toString()),
                          subtitle: Text('Lat: ${a.latitude.toStringAsFixed(4)}, Lng: ${a.longitude.toStringAsFixed(4)}'),
                        ),
                      );
                    },
                  ),
                ),
        )
      ],
    );
  }
}
