import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'app.dart';

void main() {
  final Uri initialUri = Uri.base;
  usePathUrlStrategy();
  final String? initialLocation = initialUri.path.isEmpty
      ? null
      : (initialUri.hasQuery
            ? '${initialUri.path}?${initialUri.query}'
            : initialUri.path);
  runApp(CortexApp(initialLocation: initialLocation));
}
