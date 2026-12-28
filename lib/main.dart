import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'app.dart';

void main() {
  String? initialLocation;
  if (kIsWeb) {
    final Uri initialUri = Uri.base;
    usePathUrlStrategy();
    initialLocation = initialUri.path.isEmpty
        ? null
        : (initialUri.hasQuery
              ? '${initialUri.path}?${initialUri.query}'
              : initialUri.path);
  }
  runApp(CortexApp(initialLocation: initialLocation));
}
