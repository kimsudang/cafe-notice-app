import 'package:flutter_test/flutter_test.dart';

import 'package:cafe_notice_app/app.dart';

void main() {
  testWidgets('renders the tab shell with 4 tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const CafeNoticeApp());

    expect(find.text('안내방송'), findsOneWidget);
    expect(find.text('즉시 재생'), findsWidgets);
    expect(find.text('최근 재생'), findsWidgets);
    expect(find.text('자동 재생'), findsWidgets);
    expect(find.text('설정'), findsWidgets);
  });
}
