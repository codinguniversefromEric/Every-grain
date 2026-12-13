import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_journey/l10n/app_localizations.dart';
import 'package:rice_journey/widgets/book_modal.dart';
import 'package:rice_journey/widgets/journal_dialog.dart';

void main() {
  testWidgets('The journal action fits a short landscape viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(896, 414));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(builder: (context) => TextButton(
          onPressed: () => showBookModal(
            context,
            title: 'Journal',
            content: JournalDialog(
              isFirstLetter: false,
              needsPlanting: false,
              onStartTask: () {},
            ),
          ),
          child: const Text('Open journal'),
        )),
      ),
    ));
    await tester.tap(find.text('Open journal'));
    await tester.pumpAndSettle();
    final action = find.byType(OutlinedButton);
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(action, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
