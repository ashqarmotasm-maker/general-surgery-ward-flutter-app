import 'package:flutter/material.dart';

import 'data/ward_data.dart';
import 'ui/ward_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final data = WardData();
  await data.load();
  runApp(WardApp(data: data));
}
