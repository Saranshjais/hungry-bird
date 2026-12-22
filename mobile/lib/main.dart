import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'services/street_zaika_api.dart';
import 'services/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final store = await LocalStore.create();
  final api = StreetZaikaApi(ApiClient());

  runApp(StreetZaikaApp(store: store, api: api));
}
