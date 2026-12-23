import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/site_prototype_view.dart';

class SitePrototypePage extends StatelessWidget {
  const SitePrototypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.site)),
      body: const SitePrototypeView(),
    );
  }
}
