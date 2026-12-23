import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import 'pages/analytics_prototype_page.dart';

class AnalyticsPrototypeRouteConfig extends AppRouteConfig {
  static const basePath = 'prototypes';

  @override
  final fullPath = '/$basePath/analytics';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) => true;

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AnalyticsPrototypeRoute();
  }
}

class AnalyticsPrototypeRoute extends AppRoute {
  @override
  String toPath() => '/${AnalyticsPrototypeRouteConfig.basePath}/analytics';

  @override
  Widget toScreen({Object? extra}) {
    return const AnalyticsPrototypePage();
  }
}
