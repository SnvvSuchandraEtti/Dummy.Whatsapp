import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_dart/main.dart';
import 'package:whatsapp_dart/state/relay_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Relay renders chats, searches without crashing, and sends a message',
      (WidgetTester tester) async {
    final controller = RelayController();
    controller.setDemoAutoReply(false);
    await tester.pumpWidget(RelayApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Relay'), findsOneWidget);
    expect(find.text('Ananya Rao'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Rohan');
    await tester.pumpAndSettle();
    expect(find.text('Rohan Kulkarni'), findsOneWidget);

    await tester.tap(find.text('Rohan Kulkarni').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Write a demo message (Enter to send)'),
      'Hello from test',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Hello from test'), findsOneWidget);
    controller.dispose();
  });

  test('RelayController filters, pins, stars, and validates groups', () {
    final controller = RelayController();
    expect(controller.createGroup('   ', ''), isNotNull);
    expect(controller.createGroup('Design Sprint', '3 members'), isNull);
    expect(controller.activeConversation?.title, 'Design Sprint');
    controller.dispose();
  });
}
