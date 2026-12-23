import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/animations_prototype_controller.dart';
import 'controllers/animations_prototype_store.dart';
import 'pages/animations_prototype_page.dart';

class AnimationsPrototypeRouteConfig extends AppRouteConfig {
  static const basePath = 'prototypes';

  @override
  final fullPath = '/$basePath/animations';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) => true;

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AnimationsPrototypeRoute();
  }
}

class AnimationsPrototypeRoute extends AppRoute {
  late final store = AppDependencies.stores.keep(AnimationsPrototypeStore.new);

  @override
  String toPath() => '/${AnimationsPrototypeRouteConfig.basePath}/animations';

  @override
  Widget toScreen({Object? extra}) {
    return AnimationsPrototypePage(
      controller: AnimationsPrototypeController(store: store),
    );
  }
}
