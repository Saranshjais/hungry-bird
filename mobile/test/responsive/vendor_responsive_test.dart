// Vendor detail (+ its sheets), "see all" lists and notifications.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:street_zaika_app/screens/vendor/review_media_viewer.dart';
import 'package:street_zaika_app/screens/vendor/review_media_widgets.dart';
import 'package:street_zaika_app/screens/vendor/vendor_detail_screen.dart';
import 'package:street_zaika_app/screens/vendor/vendor_sheets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/media_fakes.dart';
import 'fixtures.dart';
import 'harness.dart';

Future<void> _openReportSheet(WidgetTester tester) async {
  await pushTo(tester, '/vendor/101');
  showReportSheet(
    tester.element(find.byType(VendorDetailScreen)),
    targetType: 'vendor',
    targetId: 101,
    title: 'Report this listing',
  );
  await settle(tester);
}

Future<void> _openReviewSheet(WidgetTester tester) async {
  await pushTo(tester, '/vendor/101');
  // The bottom-bar review button (it may be icon-only on narrow screens).
  await tester.tap(find.byIcon(Icons.rate_review_outlined));
  await settle(tester);
}

/// A picked photo and video next to the ones already on the review, with a refused file's message.
Future<void> _openReviewSheetWithFiles(WidgetTester tester) async {
  ImagePickerPlatform.instance = FakeImagePicker()
    ..results.addAll([
      [pickedFile('IMG_20261222_101112_portrait.jpg'), pickedFile('holiday-animation.gif', head: 'GIF89a'.codeUnits)],
    ]);
  await _openReviewSheet(tester);
  await tapVisible(tester, find.text('Add photos / video').hitTestable());
  await tester.tap(find.text('Choose photos'));
  await settle(tester);
}

/// Opens the full-screen viewer on [page] of the strip.
Future<void> _openViewer(WidgetTester tester, {int page = 0}) async {
  await pushTo(tester, '/vendor/101');
  final strip = tester.widget<CustomerMediaStrip>(find.byType(CustomerMediaStrip, skipOffstage: false));
  showReviewMediaViewer(tester.element(find.byType(VendorDetailScreen)), entries: strip.entries, initialIndex: page);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlayer());

  responsiveScenario(Scenario('vendor_detail', open: (tester) => pushTo(tester, '/vendor/101')));
  responsiveScenario(Scenario('vendor_detail_minimal', open: (tester) => pushTo(tester, '/vendor/103')));
  responsiveScenario(const Scenario('review_sheet', modal: true, open: _openReviewSheet));
  responsiveScenario(const Scenario('review_sheet_keyboard', modal: true, keyboard: true, open: _openReviewSheet));
  responsiveScenario(Scenario('vendor_detail_my_media', loggedIn: true, open: (tester) => pushTo(tester, '/vendor/101')));
  responsiveScenario(const Scenario('review_sheet_files', loggedIn: true, modal: true, open: _openReviewSheetWithFiles));
  responsiveScenario(const Scenario('media_viewer_photo', open: _openViewer));
  responsiveScenario(Scenario('media_viewer_video', open: (tester) => _openViewer(tester, page: 4)));
  responsiveScenario(const Scenario('report_sheet', modal: true, open: _openReportSheet));
  responsiveScenario(const Scenario('report_sheet_keyboard', modal: true, keyboard: true, open: _openReportSheet));
  responsiveScenario(Scenario('vendor_list', open: (tester) => pushTo(tester, '/vendors?category=kachori-samosa')));
  responsiveScenario(Scenario('notifications', open: (tester) => pushTo(tester, '/notifications')));
  responsiveScenario(
      Scenario('notifications_empty', mode: FixtureMode.empty, open: (tester) => pushTo(tester, '/notifications')));
}
