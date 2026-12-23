// Photos and videos on reviews, in the real app: adding them to a review, watching a video get
// processed, the full-screen viewer, and deleting. The pickers and video player are fakes.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:street_zaika_app/app.dart';
import 'package:street_zaika_app/core/api_client.dart';
import 'package:street_zaika_app/core/router.dart';
import 'package:street_zaika_app/screens/auth/login_screen.dart';
import 'package:street_zaika_app/screens/vendor/review_media_viewer.dart';
import 'package:street_zaika_app/screens/vendor/review_media_widgets.dart';
import 'package:street_zaika_app/services/local_store.dart';
import 'package:street_zaika_app/services/street_zaika_api.dart';
import 'package:street_zaika_app/widgets/common.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'responsive/fixtures.dart';
import 'responsive/harness.dart';
import 'support/media_fakes.dart';

/// One stall whose reviews and files change like on the server. Everything else comes from [fakeBackend].
class _Server {
  final List<String> calls = [];
  final List<Map<String, dynamic>> mine = [];
  bool hasReview = false;
  bool mediaEnabled = true;
  String? text = 'Loved it';

  /// Answers for the next uploads; then every upload is accepted.
  final List<Future<http.Response> Function()> uploads = [];
  int _nextId = 100;

  final others = [
    {
      'id': 2,
      'rating_value': 4,
      'review_text': 'Great kachori',
      'author_name': 'Meera',
      'created_at': '2026-09-20T10:00:00',
      'media': [mediaJson(21, type: 'video', duration: 12), mediaJson(22)],
    },
  ];

  Map<String, dynamic> get _myReview => {
        'id': 1,
        'rating_value': 5,
        'review_text': text,
        'author_name': 'Priya',
        'created_at': '2026-10-01T10:00:00',
        'is_mine': true,
        'media': mine,
      };

  http.Client client() {
    final inner = fakeBackend(FixtureMode.stress);
    return MockClient((request) async {
      final path = request.url.path;
      final call = '${request.method} $path';
      calls.add(call);
      switch (call) {
        case 'GET /api/app/config':
          final config = appConfig(FixtureMode.stress);
          if (!mediaEnabled) config.remove('review_media');
          return reply(config);
        case 'GET /api/vendors/101':
          return reply({...stressVendorDetail(), 'nearby': [], 'reviews': [if (hasReview) _myReview, ...others]});
        case 'POST /api/vendors/101/rate':
          final updated = hasReview;
          hasReview = true;
          text = (jsonDecode(request.body) as Map)['review_text'] as String?;
          return reply({'success': true, 'review': _myReview, 'avg_rating': 4.5, 'total_ratings': 2, 'updated': updated});
        case 'POST /api/reviews/1/media':
          if (uploads.isNotEmpty) return uploads.removeAt(0)();
          return accept();
        case 'GET /api/reviews/1/media':
          return reply({'success': true, 'media': mine});
        case 'DELETE /api/reviews/1':
          hasReview = false;
          mine.clear();
          return reply({'success': true, 'avg_rating': 4.0, 'total_ratings': 1});
      }
      if (call.startsWith('DELETE /api/reviews/1/media/')) {
        mine.removeWhere((m) => '${m['id']}' == path.split('/').last);
        return reply({'success': true});
      }
      return http.Response.fromStream(await inner.send(http.Request(request.method, request.url)..bodyBytes = request.bodyBytes));
    });
  }

  http.Response accept({String type = 'image', String status = 'ready'}) {
    final media = mediaJson(_nextId++, type: type, status: status);
    mine.add(media);
    return reply({'success': true, 'media': media}, 201);
  }

  static http.Response reply(Object body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
}

void main() {
  late _Server server;
  late FakeImagePicker picker;
  late FakeVideoPlayer video;

  setUp(() {
    server = _Server();
    ImagePickerPlatform.instance = picker = FakeImagePicker();
    VideoPlayerPlatform.instance = video = FakeVideoPlayer();
  });

  Future<void> boot(WidgetTester tester, {bool loggedIn = true, Map<String, Object> prefs = const {}}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    appReady.value = false;
    SharedPreferences.setMockInitialValues({'pref_onboarding_done': true, ...prefs});
    FlutterSecureStorage.setMockInitialValues(loggedIn ? {'auth_token': 'test-token'} : {});
    PackageInfo.setMockInitialValues(
        appName: 'Street Zaika', packageName: 'x', version: '1.0.0', buildNumber: '1', buildSignature: '');
    final api = StreetZaikaApi(ApiClient(client: server.client(), baseUrl: 'https://api.test'));
    await tester.pumpWidget(StreetZaikaApp(store: await LocalStore.create(), api: api));
    await settle(tester, const Duration(seconds: 2));
    await pushTo(tester, '/vendor/101');
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.rate_review_outlined));
    await settle(tester);
  }

  Finder inSheet(Finder finder) => find.descendant(of: find.byType(BottomSheet), matching: finder);

  Future<void> tapInSheet(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(inSheet(finder));
    await tester.pump();
    await tester.tap(inSheet(finder));
    await settle(tester);
  }

  Future<void> addFrom(WidgetTester tester, String source) async {
    await tapInSheet(tester, find.text('Add photos / video'));
    await tester.tap(find.text(source));
    await settle(tester);
  }

  Future<void> rate(WidgetTester tester) => tapInSheet(tester, find.bySemanticsLabel('5 stars'));

  /// The bottom bar's review button, which is only an icon on narrow phones.
  Finder reviewButton(String label) =>
      find.byWidgetPredicate((w) => w is ActionButtonRow && w.secondaryLabel == label, description: 'button "$label"');

  int uploadsSent() => server.calls.where((c) => c == 'POST /api/reviews/1/media').length;

  testWidgets('photos and a video are added, posted once and shown on the page', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await rate(tester);
    picker.results.addAll([
      [pickedFile('a.jpg'), pickedFile('b.jpg')],
      [pickedVideo('c.mp4')],
    ]);
    await addFrom(tester, 'Choose photos');
    await addFrom(tester, 'Record a video');
    // Originals, never re-encoded on the phone.
    expect(picker.calls, ['images limit=5 quality=null width=null', 'video camera max=60']);
    expect(find.text('2 of 5 photos • 1 of 1 video'), findsOneWidget);
    await tapInSheet(tester, find.bySemanticsLabel('Remove photo 2'));
    expect(find.text('1 of 5 photos • 1 of 1 video'), findsOneWidget);

    server.uploads.add(() async => server.accept());
    server.uploads.add(() async => server.accept(type: 'video', status: 'processing'));
    await tester.ensureVisible(find.text('Post review'));
    await tester.tap(find.text('Post review'));
    await tester.tap(find.text('Post review'), warnIfMissed: false);
    await settle(tester);

    expect(server.calls.where((c) => c == 'POST /api/vendors/101/rate'), hasLength(1));
    expect(uploadsSent(), 2);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Thanks! Your review is live'), findsOneWidget);
    await reveal(tester, find.text('Processing'));
    expect(find.text('Customer photos & videos', skipOffstage: false), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed file keeps the review, shows why and can be retried', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await rate(tester);
    picker.results.add([pickedFile('a.jpg'), pickedFile('b.jpg')]);
    await addFrom(tester, 'Choose photos');
    server.uploads.add(() async => server.accept());
    server.uploads.add(() async => _Server.reply({'error': 'We couldn\'t upload this file. Please try again.', 'code': 'MEDIA_UPLOAD_FAILED'}, 502));
    await tapInSheet(tester, find.text('Post review'));

    expect(find.textContaining('Photo 2: We couldn\'t upload this file.'), findsOneWidget);
    expect(find.textContaining('Your review is posted'), findsOneWidget);
    await tapInSheet(tester, find.text('Retry'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(uploadsSent(), 3);
    expect(server.calls.where((c) => c == 'POST /api/vendors/101/rate'), hasLength(1));
    expect(server.mine, hasLength(2));
  });

  testWidgets('dragging the sheet away after a failure still shows the saved review', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await rate(tester);
    picker.results.add([pickedFile('a.jpg')]);
    await addFrom(tester, 'Choose photos');
    server.uploads.add(() async => _Server.reply({'error': 'Nope', 'code': 'MEDIA_NOT_CONFIGURED'}, 503));
    await tapInSheet(tester, find.text('Post review'));
    expect(find.text('Finish without them'), findsOneWidget);
    // By its handle: the form is taller than this screen, so a swipe on it scrolls it.
    final sheet = tester.getRect(find.byType(BottomSheet));
    await tester.flingFrom(sheet.topCenter + const Offset(0, 24), const Offset(0, 600), 2000);
    await settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(reviewButton('Edit review'), findsOneWidget);
  });

  testWidgets('leaving during an upload asks first; stopping keeps the review', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await rate(tester);
    picker.results.add([pickedFile('a.jpg')]);
    await addFrom(tester, 'Choose photos');
    final hang = Completer<http.Response>();
    server.uploads.add(() => hang.future);
    await tapInSheet(tester, find.text('Post review'));
    expect(find.textContaining('Uploading 1 of 1'), findsOneWidget);

    // A swipe down does nothing, and Back asks.
    await tester.fling(find.textContaining('Uploading 1 of 1'), const Offset(0, 500), 2000);
    await settle(tester);
    expect(find.textContaining('Uploading 1 of 1'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.text('Keep uploading'));
    await settle(tester);
    expect(find.textContaining('Uploading 1 of 1'), findsOneWidget);
    await tester.tapAt(const Offset(200, 5));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(reviewButton('Edit review'), findsOneWidget);
    hang.complete(server.accept());
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an upload that ends while "Stop uploading?" is open closes both', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await rate(tester);
    picker.results.add([pickedFile('a.jpg')]);
    await addFrom(tester, 'Choose photos');
    final hang = Completer<http.Response>();
    server.uploads.add(() => hang.future);
    await tapInSheet(tester, find.text('Post review'));
    await tester.binding.handlePopRoute();
    await settle(tester);
    hang.complete(server.accept());
    await settle(tester);
    expect(find.text('Stop uploading?'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(reviewButton('Edit review'), findsOneWidget, reason: 'still on the vendor page');
  });

  testWidgets('files already on my review can be removed and count toward the limit', (tester) async {
    server
      ..hasReview = true
      ..mine.addAll([for (var id = 1; id <= 5; id++) mediaJson(id)]);
    await boot(tester);
    await openSheet(tester);
    expect(find.text('5 of 5 photos • 0 of 1 video'), findsOneWidget);
    await tapInSheet(tester, find.text('Add photos / video'));
    expect(find.text('No more photos can be added'), findsNWidgets(2));
    await tester.tapAt(const Offset(200, 5));
    await settle(tester);
    await tapInSheet(tester, find.bySemanticsLabel('Remove photo 1'));
    expect(find.text('Remove this photo?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await settle(tester);
    expect(server.calls, contains('DELETE /api/reviews/1/media/1'));
    expect(find.text('4 of 5 photos • 0 of 1 video'), findsOneWidget);
    // Closing without saving keeps the removal on the page.
    await tester.binding.handlePopRoute();
    await settle(tester);
    final grid = find.byWidgetPredicate((w) => w is ReviewMediaGrid && w.review.isMine, skipOffstage: false);
    expect(tester.widget<ReviewMediaGrid>(grid).review.media, hasLength(4));
  });

  testWidgets('guests are asked to log in; without storage nothing is offered', (tester) async {
    await boot(tester, loggedIn: false);
    await openSheet(tester);
    expect(find.text('Add photos / video'), findsNothing);
    await tapInSheet(tester, find.text('Log in to add photos or video'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('hidden when the server has no media storage', (tester) async {
    server.mediaEnabled = false;
    await boot(tester);
    await openSheet(tester);
    expect(find.text('Post review'), findsOneWidget);
    expect(find.text('Add photos / video'), findsNothing);
  });

  testWidgets('a denied camera explains what to do', (tester) async {
    await boot(tester);
    await openSheet(tester);
    picker.error = PlatformException(code: 'camera_access_denied');
    await addFrom(tester, 'Take a photo');
    expect(find.textContaining('Allow camera access'), findsOneWidget);
  });

  testWidgets('a review interrupted by Android closing the app comes back', (tester) async {
    final file = pickedFile('a.jpg');
    picker.lost = LostDataResponse(file: file, files: [file], type: RetrieveType.image);
    await boot(tester, prefs: {
      'review_media_draft': jsonEncode({'vendor_id': 101, 'rating': 4, 'text': 'Crispy!'}),
    });
    await openSheet(tester);
    expect(find.text('Crispy!'), findsOneWidget);
    expect(find.text('Really good'), findsOneWidget);
    expect(find.text('1 of 5 photos • 0 of 1 video'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a processing video is checked every 5 s until it is ready', (tester) async {
    server
      ..hasReview = true
      ..mine.add(mediaJson(9, type: 'video', status: 'processing'));
    await boot(tester);
    int polls() => server.calls.where((c) => c == 'GET /api/reviews/1/media').length;
    final before = polls();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(polls(), before + 2);

    // Not in the background.
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(seconds: 20));
    expect(polls(), before + 2);
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }

    server.mine[0] = mediaJson(9, type: 'video', duration: 30);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    final done = polls();
    await reveal(tester, find.text('0:30'));
    await tester.pump(const Duration(seconds: 30));
    expect(polls(), done);
  });

  testWidgets('polling gives up after 3 minutes and stops with the page', (tester) async {
    server
      ..hasReview = true
      ..mine.add(mediaJson(9, type: 'video', status: 'processing'));
    await boot(tester);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
    expect(server.calls.where((c) => c == 'GET /api/reviews/1/media').length, 36);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the viewer plays, pauses when swiped or in the background, and reports', (tester) async {
    await boot(tester);
    await tapVisible(tester, find.bySemanticsLabel('Video by Meera, 1 of 2'));
    expect(find.byType(ReviewMediaViewer), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('Meera'), findsOneWidget);
    expect(video.calls.first, 'create https://media.test/21.mp4');
    expect(video.playing, hasLength(1));

    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(video.playing, isEmpty);
    await tester.tap(find.byTooltip('Play'));
    await settle(tester);
    expect(video.playing, hasLength(1));
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await settle(tester);
    expect(video.calls, contains('seek'));

    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(video.playing, isEmpty);
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(video.playing, isEmpty, reason: 'does not start by itself again');

    await tester.tap(find.byTooltip('Play'));
    await settle(tester);
    await tester.tap(find.byTooltip('Report review'));
    await settle(tester);
    expect(find.text('Report this review'), findsOneWidget);
    expect(video.playing, isEmpty);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    await settle(tester);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(video.open, isEmpty, reason: 'the swiped-away player is closed');
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(find.byType(ReviewMediaViewer), findsNothing);
  });

  testWidgets('deleting my review updates the rating', (tester) async {
    server
      ..hasReview = true
      ..mine.add(mediaJson(9));
    await boot(tester);
    await reveal(tester, find.byTooltip('Review options'));
    await tapVisible(tester, find.byTooltip('Review options'));
    await tester.tap(find.text('Delete review'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(server.calls, contains('DELETE /api/reviews/1'));
    expect(find.text('Your review was deleted'), findsOneWidget);
    expect(find.text('Loved it', skipOffstage: false), findsNothing);
    expect(find.text('1 rating', skipOffstage: false), findsOneWidget);
    expect(reviewButton('Review'), findsOneWidget);
  });
}
