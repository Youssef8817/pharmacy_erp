import 'package:flutter/material.dart';
import 'package:front/app.dart';
import 'package:front/core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const PharmacyApp());
}
