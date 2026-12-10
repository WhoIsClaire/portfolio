import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/routes/home_page.dart';
import 'package:test7/routes/login_page.dart';
import 'package:test7/routes/personal_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late _NetworkBlocker networkBlocker;
  late HttpOverrides? previousHttpOverrides;
  late List<String> permissionCalls;

  setUp(() {
    previousHttpOverrides = HttpOverrides.current;
    networkBlocker = _NetworkBlocker();
    HttpOverrides.global = networkBlocker;
    permissionCalls = [];
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      permissionCalls.add(call.method);
      return 0;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(permissionChannel, null);
    HttpOverrides.global = previousHttpOverrides;
  });

  testWidgets('guest HomePage loads the local merchant without side effects', (
    tester,
  ) async {
    final repository = DemoRepository();
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpPage(
      tester,
      repository: repository,
      authProvider: authProvider,
      page: const HomePage(),
    );

    expect(find.text('Portfolio Demo Finance'), findsOneWidget);
    expect(networkBlocker.requestCount, 0);
    expect(permissionCalls, isEmpty);
  });

  testWidgets('demo login stays local and skips permission collection', (
    tester,
  ) async {
    final repository = DemoRepository();
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpPage(
      tester,
      repository: repository,
      authProvider: authProvider,
      page: const LoginPage(),
    );
    await tester.enterText(find.byType(TextField).at(0), 'demo');
    await tester.enterText(find.byType(TextField).at(1), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, '登 入'));
    await tester.pumpAndSettle();

    expect(authProvider.isDemoSession, isTrue);
    expect(find.text('Portfolio Demo Finance'), findsOneWidget);
    expect(networkBlocker.requestCount, 0);
    expect(permissionCalls, isEmpty);
  });

  testWidgets('demo login never enters the backend password reset page', (
    tester,
  ) async {
    final repository = _PasswordResetDemoRepository();
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpPage(
      tester,
      repository: repository,
      authProvider: authProvider,
      page: const LoginPage(),
    );
    await tester.enterText(find.byType(TextField).at(0), 'demo');
    await tester.enterText(find.byType(TextField).at(1), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, '登 入'));
    await tester.pumpAndSettle();

    expect(find.text('本機示範帳號不支援重設密碼'), findsOneWidget);
    expect(repository.activeSession, isNull);
    expect(authProvider.isDemoSession, isFalse);
    expect(networkBlocker.requestCount, 0);
    expect(permissionCalls, isEmpty);
  });

  testWidgets('demo PersonalPage shows a local read-only profile', (
    tester,
  ) async {
    final repository = DemoRepository();
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);
    await _setDemoSession(repository, authProvider);
    _setPhoneViewport(tester);

    await _pumpPage(
      tester,
      repository: repository,
      authProvider: authProvider,
      page: const PersonalPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('本機示範個人資料'), findsOneWidget);
    expect(find.text('Alex Demo'), findsOneWidget);
    expect(find.text('以下均為合成資料，僅供展示；不會連線或上傳。'), findsOneWidget);
    expect(find.text('送出資料'), findsNothing);
    expect(networkBlocker.requestCount, 0);
    expect(permissionCalls, isEmpty);
  });

  testWidgets(
    'demo logout clears the local session without contacting backend',
    (tester) async {
      final repository = DemoRepository();
      final authProvider = AuthProvider();
      addTearDown(authProvider.dispose);
      await _setDemoSession(repository, authProvider);
      _setPhoneViewport(tester);

      await _pumpPage(
        tester,
        repository: repository,
        authProvider: authProvider,
        page: const HomePage(),
      );
      await tester.tap(find.text('登出'));
      await tester.pumpAndSettle();

      expect(repository.activeSession, isNull);
      expect(authProvider.isDemoSession, isFalse);
      expect(authProvider.token, isNull);
      expect(authProvider.account, isNull);
      expect(find.text('登入'), findsOneWidget);
      expect(networkBlocker.requestCount, 0);
      expect(permissionCalls, isEmpty);
    },
  );
}

Future<void> _setDemoSession(
  DemoRepository repository,
  AuthProvider authProvider,
) async {
  final session = await repository.login('demo', 'demo1234');
  if (session == null) throw StateError('Demo login fixture is unavailable.');

  authProvider.setDemoSession(true);
  authProvider.setToken(session.token);
  authProvider.setAccount(session.user.account);
  authProvider.setQrName(session.qrName);
  authProvider.setQrLink(session.qrLink);
  authProvider.setServiceLink(session.serviceLink);
  authProvider.setQrImg(session.qrImage);
  authProvider.setHasVideo(session.hasVideo);
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required DemoRepository repository,
  required AuthProvider authProvider,
  required Widget page,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        Provider<DemoRepository>.value(value: repository),
      ],
      child: MaterialApp(home: page),
    ),
  );
  await tester.pumpAndSettle();
}

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _NetworkBlocker extends HttpOverrides {
  int requestCount = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    requestCount++;
    throw StateError('Network calls are disabled in this test.');
  }
}

class _PasswordResetDemoRepository extends DemoRepository {
  @override
  Future<DemoSession?> login(String account, String password) async {
    final session = await super.login(account, password);
    if (session == null) return null;

    return DemoSession(
      user: DemoUser(
        account: session.user.account,
        password: session.user.password,
        realName: session.user.realName,
        requiresPasswordReset: true,
      ),
      token: session.token,
    );
  }
}
