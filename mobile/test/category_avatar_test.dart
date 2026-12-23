import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:street_zaika_app/models/app_content.dart';
import 'package:street_zaika_app/widgets/common.dart';

void main() {
  Future<void> pumpChip(WidgetTester tester, FoodCategory c) => tester.pumpWidget(
        MaterialApp(home: Scaffold(body: Center(child: FilterChip(label: Text(c.name), avatar: categoryAvatar(c), onSelected: (_) {})))),
      );

  testWidgets('a category photo is a small round avatar on the chip', (tester) async {
    await pumpChip(tester, const FoodCategory(name: 'Chai', slug: 'chai', icon: '☕', imageUrl: 'https://example.com/chai.jpg'));
    final photo = find.byType(CachedNetworkImage);
    expect(find.ancestor(of: photo, matching: find.byType(ClipOval)), findsOneWidget);
    final size = tester.getSize(photo);
    expect(size.width, size.height);
    expect(size.width, inInclusiveRange(16, 32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a photo the chip keeps its emoji', (tester) async {
    await pumpChip(tester, const FoodCategory(name: 'Chai', slug: 'chai', icon: '☕'));
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.text('☕'), findsOneWidget);
    expect(find.text('Chai'), findsOneWidget);
  });

  test('no photo and no emoji means no avatar', () {
    expect(categoryAvatar(const FoodCategory(name: 'Chai', slug: 'chai')), isNull);
  });
}
