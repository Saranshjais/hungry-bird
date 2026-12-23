import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

ImageProvider localImage(XFile file) => FileImage(File(file.path));

VideoPlayerController localVideo(XFile file) =>
    VideoPlayerController.file(File(file.path), videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
