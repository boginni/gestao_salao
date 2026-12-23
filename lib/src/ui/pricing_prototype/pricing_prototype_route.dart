import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/pricing_prototype_store.dart';
import 'pages/pricing_prototype_page.dart';

class PricingPrototypeRouteConfig extends AppRouteConfig {
  static const basePath = 'prototypes';

  @override
  final fullPath = '/$basePath/pricing';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) => true;

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PricingPrototypeRoute();
  }
}

class PricingPrototypeRoute extends AppRoute {
  late final store = AppDependencies.stores.keep(PricingPrototypeStore.new);

  @override
  String toPath() => '/${PricingPrototypeRouteConfig.basePath}/pricing';

  @override
  Widget toScreen({Object? extra}) {
    return PricingPrototypePage(store: store);
  }
}
