import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:test7/main.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';

void main() {
  testWidgets('app starts on the local guest home page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          Provider<DemoRepository>(create: (_) => DemoRepository()),
          ChangeNotifierProvider(
            create:
                (context) => DemoLoanReviewProvider(
                  repository: context.read<DemoRepository>(),
                ),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Portfolio Demo Finance'), findsOneWidget);
  });
}
