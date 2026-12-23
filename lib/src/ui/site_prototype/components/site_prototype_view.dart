import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'site_header_component.dart';
import 'site_preview_component.dart';
import 'site_sections_component.dart';
import 'site_texts_component.dart';

/// The site module, laid out with sample texts: nothing is saved yet, so
/// there's no store or controller. The preview goes under the settings on
/// a phone or tablet, beside them from desktop up.
class SitePrototypeView extends StatelessWidget {
  const SitePrototypeView({super.key, this.maxWidth = 1080});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WorkspaceModuleScrollComponent(
      maxWidth: maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const SiteHeaderComponent(),
          Text(
            context.l10n.layout_only_nothing_here_is_saved_yet,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          ResponsiveLayoutWidget(
            phone: (context) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  SiteTextsComponent(),
                  SiteSectionsComponent(),
                  SitePreviewComponent(),
                ],
              );
            },
            desktop: (context) {
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [SiteTextsComponent(), SiteSectionsComponent()],
                    ),
                  ),
                  Expanded(flex: 2, child: SitePreviewComponent()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
