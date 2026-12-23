/// Previews of files picked on this device, without `dart:io` in code shared with the web build.
library;

export 'local_media_web.dart' if (dart.library.io) 'local_media_io.dart';
