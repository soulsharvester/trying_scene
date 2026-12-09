import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import '../../game_core/models/game_state.dart';
import '../builders/masjid_hall_builder.dart';
import '../camera/sutrah_camera_controller.dart';

class Sutrah3DViewport extends StatefulWidget {
  final SutrahGameState gameState;
  final int revision;

  const Sutrah3DViewport({
    super.key,
    required this.gameState,
    required this.revision,
  });

  @override
  State<Sutrah3DViewport> createState() => _Sutrah3DViewportState();
}

class _Sutrah3DViewportState extends State<Sutrah3DViewport> {
  final Scene _scene = Scene();
  final SutrahCameraController _cameraController = SutrahCameraController();
  late final MasjidHallBuilder _hallBuilder = MasjidHallBuilder(_scene);
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Scene.initializeStaticResources().then((_) {
      _hallBuilder.rebuildFromState(widget.gameState);
      if (mounted) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  void didUpdateWidget(covariant Sutrah3DViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && oldWidget.revision != widget.revision) {
      _hallBuilder.rebuildFromState(widget.gameState);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Center(child: CircularProgressIndicator());
    }
    return SceneView(
      _scene,
      cameraBuilder: (elapsed) =>
          _cameraController.computeCamera(widget.gameState, elapsed.inMilliseconds / 1000.0),
    );
  }
}