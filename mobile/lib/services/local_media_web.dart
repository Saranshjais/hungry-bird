import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

// In browsers a picked file's path is a blob: URL.

ImageProvider localImage(XFile file) => NetworkImage(file.path);

VideoPlayerController localVideo(XFile file) =>
    VideoPlayerController.networkUrl(Uri.parse(file.path), videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
