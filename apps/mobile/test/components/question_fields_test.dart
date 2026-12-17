import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/forms/checked_field.dart';
import 'package:mobile_prayer_tools/components/forms/question_fields.dart';
import 'package:mobile_prayer_tools/models/campaign_form.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

void main() {
  const questions = [
    FormQuestion(key: 'a', kind: 'text', label: 'Church', required: true),
    FormQuestion(
      key: 'b',
      kind: 'select',
      label: 'Group',
      required: true,
      options: [(key: 'o1', label: 'Youth')],
    ),
    FormQuestion(key: 'c', kind: 'checkbox', label: 'Agree', required: true),
    FormQuestion(key: 'd', kind: 'text', label: 'Other', required: false),
  ];

  testWidgets(
    'sending marks each required question left out until it is answered, '
    'and scrolls to the first',
    (tester) async {
      final key = GlobalKey<FormState>();
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final FormAnswers answers = {};
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppStrings.localizationsDelegates,
          supportedLocales: AppStrings.supportedLocales,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                controller: scroll,
                child: Column(
                  children: [
                    Form(
                      key: key,
                      child: QuestionFields(
                        questions: questions,
                        answers: answers,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: 2000),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Required'), findsNothing);

      scroll.jumpTo(1500);
      expect(checkFields(key), 'Required');
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsNWidgets(3));
      expect(scroll.offset, 0);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox)).side?.color,
        AppPalette.light.danger,
      );

      await tester.enterText(find.byType(TextField).first, 'Grace');
      await tester.pump();
      expect(find.text('Required'), findsNWidgets(2));

      await tester.tap(find.text('Agree *'));
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Youth').last);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsNothing);
      expect(checkFields(key), isNull);
    },
  );
}
