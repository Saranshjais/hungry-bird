// Photos and videos on reviews: models, file checks, the multipart upload (over a real local
// connection) and the upload queue.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:street_zaika_app/core/api_client.dart';
import 'package:street_zaika_app/core/formatters.dart';
import 'package:street_zaika_app/models/app_content.dart';
import 'package:street_zaika_app/models/review.dart';
import 'package:street_zaika_app/models/review_media.dart';
import 'package:street_zaika_app/screens/vendor/review_media_queue.dart';
import 'package:street_zaika_app/services/review_media_picker.dart';
import 'package:street_zaika_app/services/street_zaika_api.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'support/media_fakes.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

Map<String, dynamic> _image(int id) =>
    {'id': id, 'type': 'image', 'status': 'ready', 'url': 'https://m/$id', 'thumb_url': 'https://t/$id', 'width': 1500, 'height': 2000, 'duration': null};

UploadFile _bytes(int length, {String name = 'a.jpg', int chunk = 1000}) => UploadFile(
      name: name,
      length: length,
      openRead: () async* {
        for (var sent = 0; sent < length; sent += chunk) {
          yield List.filled(length - sent < chunk ? length - sent : chunk, 7);
        }
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeVideoPlayer video;

  setUp(() => VideoPlayerPlatform.instance = video = FakeVideoPlayer());

  group('models', () {
    test('media of every kind is read, and a missing list is empty', () {
      final review = Review.fromJson({
        'id': 1,
        'rating_value': 4,
        'media': [
          _image(7),
          {'id': 8, 'type': 'video', 'status': 'processing', 'url': null, 'thumb_url': null, 'duration': 12.4},
          {'id': 9, 'type': 'video', 'status': 'failed'},
        ],
      });
      final [photo, processing, failed] = review.media;
      expect(photo.isReady, isTrue);
      expect((photo.width, photo.height, photo.duration), (1500, 2000, null));
      expect((processing.isVideo, processing.isProcessing, processing.isReady), (true, true, false));
      expect(processing.duration, const Duration(milliseconds: 12400));
      expect((failed.isFailed, failed.isReady), (true, false));
      expect(Review.fromJson({'id': 1}).media, isEmpty);
      expect(review.copyWith(media: const []).rating, 4);
    });

    test('limits come from the app config; without them the feature is off', () {
      final on = AppSettings.fromJson({
        'review_media': {'enabled': true, 'max_photos': 3, 'max_photo_bytes': 1000, 'max_videos': 2, 'max_video_bytes': 2000, 'max_video_seconds': 30},
      }).reviewMedia;
      expect((on.enabled, on.maxPhotos, on.maxPhotoBytes, on.maxVideos, on.maxVideoBytes, on.maxVideoSeconds), (true, 3, 1000, 2, 2000, 30));
      expect(AppSettings.fromJson({}).reviewMedia.enabled, isFalse);
    });

    test('sizes and times read naturally', () {
      expect(Fmt.megabytes(10 * 1024 * 1024), '10 MB');
      expect(Fmt.megabytes(12900000), '12.3 MB');
      expect(Fmt.clock(const Duration(seconds: 65)), '1:05');
    });
  });

  group('file checks', () {
    const limits = ReviewMediaConfig(enabled: true, maxPhotoBytes: 3000, maxVideoBytes: 5000);
    final picker = ReviewMediaPicker();
    Matcher refused(String text) => throwsA(isA<MediaRejected>().having((e) => e.message, 'message', contains(text)));

    test('the type comes from the bytes, not the name', () {
      expect(detectMediaType(jpegHead), ReviewMediaType.image);
      expect(detectMediaType([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]), ReviewMediaType.image);
      expect(detectMediaType('RIFF1234WEBP'.codeUnits), ReviewMediaType.image);
      expect(detectMediaType(ftyp('heic')), ReviewMediaType.image);
      expect(detectMediaType(ftyp('qt  ')), ReviewMediaType.video);
      expect(detectMediaType(ftyp('isom')), ReviewMediaType.video);
      expect(detectMediaType([0x1A, 0x45, 0xDF, 0xA3]), ReviewMediaType.video);
      expect(detectMediaType(ftyp('avif')), isNull);
      expect(detectMediaType('GIF89a'.codeUnits), isNull);
      expect(detectMediaType(const []), isNull);
    });

    test('unsupported, too large and too long files are refused with a clear reason', () async {
      expect((await picker.check(pickedFile('a.jpg'), limits)).type, ReviewMediaType.image);
      await expectLater(picker.check(pickedFile('a.jpg', head: 'GIF89a'.codeUnits), limits), refused('supported'));
      await expectLater(picker.check(pickedFile('big.jpg', size: 3001), limits), refused('Photos can be up to'));
      await expectLater(picker.check(pickedVideo('big.mp4', size: 5001), limits), refused('Videos can be up to'));
      final clip = await picker.check(pickedVideo('a.mp4'), limits);
      expect((clip.type, clip.duration), (ReviewMediaType.video, const Duration(seconds: 12)));
      video.duration = const Duration(milliseconds: 60400);
      await picker.check(pickedVideo('a.mp4'), limits);
      video.duration = const Duration(seconds: 75);
      await expectLater(picker.check(pickedVideo('a.mp4'), limits), refused('75 seconds long'));
      await pumpEventQueue();
      expect(video.open, isEmpty, reason: 'every probe is closed again');
    });
  });

  group('ApiClient.upload', () {
    test('sends one multipart file with the session token', () async {
      late http.Request sent;
      final api = StreetZaikaApi(ApiClient(
        baseUrl: 'https://api.test',
        client: MockClient((request) async {
          sent = request;
          return _json({'success': true, 'media': _image(7)}, 201);
        }),
      )..token = 'abc');
      final progress = <double>[];
      final media = await api.uploadReviewMedia(5, _bytes(2500, name: 'dish.jpg'), onProgress: progress.add);

      expect(media.id, 7);
      expect((sent.method, sent.url.path), ('POST', '/api/reviews/5/media'));
      expect(sent.headers['Authorization'], 'Bearer abc');
      expect(sent.headers['content-type'], startsWith('multipart/form-data; boundary='));
      final body = latin1.decode(sent.bodyBytes);
      expect(body, contains('name="file"; filename="dish.jpg"'));
      expect('\x07'.allMatches(body).length, 2500);
      expect(progress, [0.4, 0.8, 1.0]);
    });

    test('errors are handled like any other call', () async {
      var expired = 0;
      ApiClient client(http.Response answer) => ApiClient(baseUrl: 'https://api.test', client: MockClient((_) async => answer))
        ..token = 'abc'
        ..onSessionExpired = () => expired++;
      Future<ApiException> fail(ApiClient c) async {
        try {
          await c.upload('/x', file: _bytes(10));
        } on ApiException catch (e) {
          return e;
        }
        throw StateError('expected a failure');
      }

      final limit = await fail(client(_json({'success': false, 'error': 'A review can have up to 5 photos.', 'code': 'MEDIA_LIMIT'}, 400)));
      expect((limit.code, limit.message), (ApiErrorCode.mediaLimit, 'A review can have up to 5 photos.'));
      final proxy = await fail(client(http.Response('<html>too big</html>', 413)));
      expect((proxy.code, proxy.message), (ApiErrorCode.fileTooLarge, 'This file is too large.'));
      final session = client(_json({'error': 'Log in', 'code': 'UNAUTHORIZED'}, 401));
      expect((await fail(session)).isUnauthorized, isTrue);
      expect((session.token, expired), (null, 1));
    });

    test('streams over a real connection, and cancelling drops it', () async {
      // The test binding blocks real HTTP; this server is local.
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        var received = 0;
        final hanging = Completer<void>();
        server.listen((request) async {
          try {
            await for (final chunk in request) {
              received += chunk.length;
              if (request.uri.path == '/hang' && !hanging.isCompleted) hanging.complete();
            }
            if (request.uri.path == '/hang') return;
            request.response
              ..statusCode = 201
              ..write('{"ok": true}');
            await request.response.close();
          } catch (_) {
            // The client went away.
          }
        });
        final client = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
        const size = 3 * 1024 * 1024;
        var last = 0.0;
        expect(await client.upload('/ok', file: _bytes(size, chunk: 64 * 1024), onProgress: (p) => last = p), {'ok': true});
        expect(received, greaterThan(size));
        expect(last, 1.0);

        final cancel = Completer<void>();
        final upload = client.upload('/hang', file: _bytes(size, chunk: 64 * 1024), cancel: cancel.future);
        final expectation = expectLater(upload, throwsA(isA<ApiException>().having((e) => e.isCancelled, 'isCancelled', isTrue)));
        await hanging.future;
        cancel.complete();
        await expectation;
        await server.close(force: true);
      }, _RealHttp());
    });
  });

  group('ReviewMediaQueue', () {
    const limits = ReviewMediaConfig(enabled: true, maxPhotos: 2);
    late List<String> calls;
    late Future<http.Response> Function(http.Request request) answer;

    ReviewMediaQueue queue({List<ReviewMedia> existing = const []}) {
      calls = [];
      final client = MockClient((request) {
        calls.add('${request.method} ${request.url.path}');
        return answer(request);
      });
      final q = ReviewMediaQueue(StreetZaikaApi(ApiClient(client: client, baseUrl: 'https://api.test')), ReviewMediaPicker(), existing: existing)
        ..limits = limits;
      addTearDown(q.dispose);
      return q;
    }

    test('keeps to the limits, counting files already on the review but not failed ones', () async {
      final q = queue(existing: const [
        ReviewMedia(id: 1),
        ReviewMedia(id: 2, type: ReviewMediaType.video, status: ReviewMediaStatus.failed),
      ]);
      await q.add([pickedFile('a.jpg'), pickedFile('b.jpg'), pickedVideo('c.mp4'), pickedVideo('d.mp4')]);
      expect(q.pending.map((p) => p.file.name), ['a.jpg', 'c.mp4']);
      expect((q.photosLeft, q.videosLeft), (0, 0));
      expect(q.problems, ['A review can have up to 2 photos, so 1 was not added.', 'A review can have up to 1 video.']);
    });

    test('one refused file stays with its reason while the others go up', () async {
      final q = queue();
      await q.add([pickedFile('a.jpg'), pickedFile('b.jpg'), pickedVideo('c.mp4')]);
      var n = 0;
      answer = (_) async => ++n == 2
          ? _json({'error': 'We couldn\'t read this file.', 'code': 'UNSUPPORTED_MEDIA'}, 400)
          : _json({'media': _image(n)}, 201);
      await q.upload(5);
      expect(n, 3);
      expect(q.existing.map((m) => m.id), [1, 3]);
      final failed = q.pending.single;
      expect((failed.file.name, failed.error, failed.canRetry), ('b.jpg', 'We couldn\'t read this file.', false));
      expect(q.canUpload, isFalse);
    });

    test('a lost connection stops the queue; a retry never sends a file twice', () async {
      final q = queue();
      await q.add([pickedFile('a.jpg'), pickedFile('b.jpg')]);
      answer = (_) async => throw http.ClientException('gone');
      await q.upload(5);
      expect(calls, ['POST /api/reviews/5/media']);
      expect(q.pending.every((p) => p.state == PendingState.failed && p.canRetry), isTrue);

      // The server had stored the first file before the connection broke.
      calls.clear();
      answer = (request) async => request.method == 'GET'
          ? _json({'media': [_image(40)]})
          : _json({'media': _image(41)}, 201);
      await q.upload(5);
      expect(calls, ['GET /api/reviews/5/media', 'POST /api/reviews/5/media']);
      expect(q.existing.map((m) => m.id), [40, 41]);
      expect(q.pending, isEmpty);
    });

    test('after a 502 from the proxy, a retry looks for the file first; after one from the server it just sends', () async {
      final q = queue();
      await q.add([pickedFile('a.jpg')]);
      answer = (_) async => http.Response('<html>Bad Gateway</html>', 502);
      await q.upload(5);
      expect(q.pending.single.canRetry, isTrue);

      calls.clear();
      answer = (request) async => request.method == 'GET'
          ? _json({'media': <Object>[]})
          : _json({'error': 'Upload failed.', 'code': 'MEDIA_UPLOAD_FAILED'}, 502);
      await q.upload(5);
      expect(calls, ['GET /api/reviews/5/media', 'POST /api/reviews/5/media']);
      expect((q.pending.single.error, q.pending.single.canRetry), ('Upload failed.', true));

      calls.clear();
      answer = (_) async => _json({'media': _image(50)}, 201);
      await q.upload(5);
      expect(calls, ['POST /api/reviews/5/media']);
      expect(q.existing.single.id, 50);
    });
  });
}

class _RealHttp extends HttpOverrides {}
