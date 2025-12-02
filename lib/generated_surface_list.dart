import 'package:flutter/material.dart';
import 'package:genui/genui.dart';

class GeneratedSurfaceList extends StatelessWidget {
  final List<String> surfaceIds;
  final GenUiConversation genUiConversation;

  const GeneratedSurfaceList({
    super.key,
    required this.surfaceIds,
    required this.genUiConversation,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        itemCount: surfaceIds.length,
        itemBuilder: (context, index) {
          // For each surface, create a GenUiSurface to display it.
          final id = surfaceIds[index];
          return GenUiSurface(host: genUiConversation.host, surfaceId: id);
        },
      ),
    );
  }
}
