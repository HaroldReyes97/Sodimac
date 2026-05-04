import 'package:flutter/material.dart';

import 'app/sodimac_app.dart';
import 'core/network/dio_client_factory.dart';
import 'data/local/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = createDio();
  final database = AppDatabase();

  runApp(SodimacApp(dio: dio, database: database));
}
