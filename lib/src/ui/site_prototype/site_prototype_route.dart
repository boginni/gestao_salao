import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import 'pages/site_prototype_page.dart';

class SitePrototypeRouteConfig extends AppRouteConfig {
  static const basePath = 'prototypes';

  @override
  final fullPath = '/$basePath/site';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) => true;

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SitePrototypeRoute();
  }
}

class SitePrototypeRoute extends AppRoute {
  @override
  String toPath() => '/${SitePrototypeRouteConfig.basePath}/site';

  @override
  Widget toScreen({Object? extra}) {
    return const SitePrototypePage();
  }
}
