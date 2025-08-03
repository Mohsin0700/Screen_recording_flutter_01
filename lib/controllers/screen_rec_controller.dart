import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter_screen_recording/flutter_screen_recording.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class ScreenRecController extends GetxController {
  late CameraController cameraController;
  VideoPlayerController? videoController;

  RxBool isCameraReady = false.obs;
  RxString recordedFilePath = "".obs;
  RxBool isRecording = false.obs;
  RxBool isVideoReady = false.obs;

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );
    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: true,
      imageFormatGroup:
          Platform.isAndroid
              ? ImageFormatGroup.yuv420
              : ImageFormatGroup.bgra8888,
    );
    await cameraController.initialize();
    isCameraReady.value = true;
    startRecording();
  }

  Future<bool> startRecording() async {
    // startRecordScreenAndAudio (with mic)
    final bool started = await FlutterScreenRecording.startRecordScreen(
      "quiz_session",
    );
    if (!started) {
      Get.snackbar("Recording Error", "Could not start screen recording.");
    } else {
      print("🎬 Recording started");
    }
    return started;
  }

  Future<void> stopRecordingAndViewVideo() async {
    isRecording.value = false;
    final path = await FlutterScreenRecording.stopRecordScreen;
    if (path == null || path.isEmpty) {
      Get.snackbar("Recording Error", "No recording file found.");
      return;
    }

    print("📁 Video saved to: $path");
    recordedFilePath.value = path;

    await initializeVideoPlayer(path);
  }

  Future<void> initializeVideoPlayer(String path) async {
    videoController?.dispose();
    videoController = VideoPlayerController.file(File(path));
    await videoController!.initialize();
    isVideoReady.value = true;
    videoController!.setLooping(true);
    await videoController!.play();
  }

  @override
  void onClose() {
    cameraController.dispose();
    videoController?.dispose();
    super.onClose();
  }
}
