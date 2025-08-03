import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:get/state_manager.dart';
import 'package:screenrec/controllers/screen_rec_controller.dart';
import 'package:video_player/video_player.dart';

class ScreenRec extends StatefulWidget {
  const ScreenRec({super.key});

  @override
  State<ScreenRec> createState() => _ScreenRecState();
}

class _ScreenRecState extends State<ScreenRec> {
  final ctrl = Get.put(ScreenRecController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ctrl.initCamera();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.lightBlueAccent,
          title: const Text("Screen Recording"),
        ),
        body: Column(
          children: [
            // Camera preview will be displayed here
            Obx(() {
              if (ctrl.isCameraReady.value) {
                return SizedBox(
                  height: 400,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CameraPreview(ctrl.cameraController),
                  ),
                );
              } else {
                return const Center(child: CupertinoActivityIndicator());
              }
            }),
            Obx(() {
              if (ctrl.isRecording.value) {
                return const Center(child: CupertinoActivityIndicator());
              } else {
                if (ctrl.isVideoReady.value) {
                  return SizedBox(child: VideoPlayer(ctrl.videoController!));
                }
                ;
                return SizedBox();
              }
            }),
            ElevatedButton(
              onPressed: ctrl.stopRecordingAndViewVideo,
              child: Text('Stop And Watch'),
            ),
          ],
        ),
      ),
    );
  }
}
