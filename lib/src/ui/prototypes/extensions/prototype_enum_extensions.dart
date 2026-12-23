import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../analytics_prototype/analytics_prototype_route.dart';
import '../../animations_prototype/animations_prototype_route.dart';
import '../../pricing_prototype/pricing_prototype_route.dart';
import '../../site_prototype/site_prototype_route.dart';
import '../entities/prototype_enum.dart';

extension PrototypeEnumExtension on PrototypeEnum {
  String titleIn(AppLocalizations l10n) {
    return switch (this) {
      PrototypeEnum.measuresAndPricing => l10n.measures_and_pricing,
      PrototypeEnum.animations => l10n.animations,
      PrototypeEnum.site => l10n.site,
      PrototypeEnum.analytics => l10n.analytics,
    };
  }

  String explanationIn(AppLocalizations l10n) {
    return switch (this) {
      PrototypeEnum.measuresAndPricing =>
        l10n.partial_use_margins_minimum_price_and_stock,
      PrototypeEnum.animations =>
        l10n.effects_that_make_the_app_feel_good_to_use,
      PrototypeEnum.site => l10n.the_salons_public_page_with_sample_texts,
      PrototypeEnum.analytics =>
        l10n.visits_to_the_public_page_with_sample_numbers,
    };
  }

  IconData get icon {
    return switch (this) {
      PrototypeEnum.measuresAndPricing => Icons.calculate_outlined,
      PrototypeEnum.animations => Icons.animation_outlined,
      PrototypeEnum.site => Icons.language_outlined,
      PrototypeEnum.analytics => Icons.insights_outlined,
    };
  }

  AppRoute route() {
    return switch (this) {
      PrototypeEnum.measuresAndPricing => PricingPrototypeRoute(),
      PrototypeEnum.animations => AnimationsPrototypeRoute(),
      PrototypeEnum.site => SitePrototypeRoute(),
      PrototypeEnum.analytics => AnalyticsPrototypeRoute(),
    };
  }
}
