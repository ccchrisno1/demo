import 'package:demo/app/app_root.dart';
import 'package:demo/app/bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('从 bootstrap 装配后应用可正常启动', (WidgetTester tester) async {
    final dependencies = await bootstrap();

    await tester.pumpWidget(AppRoot(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('简易记账'), findsOneWidget);
    expect(find.text('记一笔'), findsOneWidget);
    expect(find.text('总余额'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
