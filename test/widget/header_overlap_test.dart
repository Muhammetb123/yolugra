import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/app/localization/l10n.dart';
import 'package:yolugra/app/theme/app_theme.dart';
import 'package:yolugra/features/authentication/presentation/widgets/auth_layout.dart';
import 'package:yolugra/features/trip_search/presentation/pages/search_page.dart';

/// The part of a card that lies over the blue header must take taps like the rest of it.
void main() {
  Future<void> pump(WidgetTester tester, Widget page) => tester.pumpWidget(
    MaterialApp(
      locale: defaultLocale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: page,
    ),
  );

  testWidgets('the from field of the search page takes taps over the header', (tester) async {
    await pump(tester, const SearchPage());
    final label = tester.element(find.byType(SearchPage)).l10n.homeFrom;
    expect(find.text(label).hitTestable(), findsOneWidget);
  });

  testWidgets('the top of the sign-in card takes taps over the header', (tester) async {
    await pump(
      tester,
      AuthLayout(
        top: const SizedBox(height: 40),
        title: 'title',
        children: [
          SizedBox(
            height: 20,
            child: InkWell(onTap: () {}, child: const Text('first')),
          ),
        ],
      ),
    );
    expect(find.text('first').hitTestable(), findsOneWidget);
  });
}
