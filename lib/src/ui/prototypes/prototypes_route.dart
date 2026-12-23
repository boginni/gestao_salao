import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import 'pages/prototypes_page.dart';

class PrototypesRouteConfig extends AppRouteConfig {
  static const basePath = 'prototypes';

  @override
  final fullPath = '/$basePath';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) => true;

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PrototypesRoute();
  }
}

class PrototypesRoute extends AppRoute {
  @override
  String toPath() => '/${PrototypesRouteConfig.basePath}';

  @override
  Widget toScreen({Object? extra}) {
    return const PrototypesPage();
  }
}
