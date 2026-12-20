import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/brand_header.dart';
import '../widgets/search_form.dart';

/// How far the search card reaches up over the blue header.
const _overlap = 64.0;

/// The search tab: the blue header with the road and the full search form over it.
@RoutePage()
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          BrandHeader(
            showRoad: true,
            overlap: _overlap,
            child: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Text(l.searchTitle, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(l.appTagline, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: BrandHeader.overlapOffset(_overlap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SearchForm(onSearch: (q) => context.router.push(SearchResultsRoute(query: q))),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l.tripPaymentNote, style: theme.textTheme.bodySmall)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
