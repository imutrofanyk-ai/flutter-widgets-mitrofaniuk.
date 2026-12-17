import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/widgets/profile_widget.dart';

const user = User(id: '1', name: 'Іван Митрофанюк', email: 'ivan@example.com');

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('ProfileWidget Tests', () {
    testWidgets('expanded mode shows name, email, initials', (tester) async {
      await tester.pumpWidget(wrap(const ProfileWidget(user: user)));
      expect(find.text('Іван Митрофанюк'), findsOneWidget);
      expect(find.text('ivan@example.com'), findsOneWidget);
      expect(find.text('ІМ'), findsOneWidget);
    });

    testWidgets('edit button appears only with callback', (tester) async {
      await tester.pumpWidget(wrap(const ProfileWidget(user: user)));
      expect(find.text('Редагувати профіль'), findsNothing);

      var edits = 0;
      await tester.pumpWidget(
          wrap(ProfileWidget(user: user, onEditPressed: () => edits++)));
      await tester.tap(find.text('Редагувати профіль'));
      expect(edits, 1);
    });

    testWidgets('compact mode uses edit icon button', (tester) async {
      var edits = 0;
      await tester.pumpWidget(wrap(ProfileWidget(
        user: user,
        isCompact: true,
        onEditPressed: () => edits++,
      )));
      expect(find.text('Редагувати профіль'), findsNothing);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      expect(edits, 1);
    });

    test('User.initials handles edge cases', () {
      expect(const User(id: '2', name: '  ', email: 'a@b.c').initials, '?');
      expect(const User(id: '3', name: 'оля', email: 'a@b.c').initials, 'О');
    });
  });
}
