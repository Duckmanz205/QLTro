import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trosmart/main.dart';
import 'package:trosmart/views/auth/login_screen.dart';
import 'package:trosmart/views/auth/register_screen.dart';
import 'package:trosmart/views/auth/role_selection_screen.dart';
import 'package:trosmart/widgets/common/admin/custom_app_bar.dart';
import 'package:trosmart/widgets/common/admin/custom_bottom_navigation.dart';
import 'package:trosmart/widgets/common/change_password_dialog.dart';
import 'package:trosmart/widgets/common/user/user_app_bar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'hoTen': 'Nguyễn Thị Thanh Hương Quỳnh Anh',
    });
  });

  Future<void> pumpWithViewport(
    WidgetTester tester,
    Widget widget,
    Size size, {
    double textScale = 1.0,
    bool wrapInMaterialApp = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final List<FlutterErrorDetails> errors = [];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.exceptionAsString();
      if (!msg.contains('google_fonts') && !msg.contains('allowRuntimeFetching')) {
        errors.add(details);
      }
    };

    try {
      final child = wrapInMaterialApp
          ? MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: TextScaler.linear(textScale).clamp(
                    minScaleFactor: 0.85,
                    maxScaleFactor: 1.1,
                  ),
                ),
                child: widget,
              ),
            )
          : MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(textScale),
              ),
              child: widget,
            );

      await tester.pumpWidget(child);
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = oldOnError;
    }

    expect(
      errors.map((e) => e.exceptionAsString()).toList(),
      isEmpty,
      reason: 'Unexpected layout/runtime error at $size (scale=$textScale)',
    );
  }

  final viewports = <Size>[
    const Size(320, 568),
    const Size(360, 800),
    const Size(430, 932),
  ];

  for (final size in viewports) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('RegisterScreen fits without overflow at $size scale=$scale', (tester) async {
        await pumpWithViewport(tester, const RegisterScreen(), size, textScale: scale);
        expect(find.text('Khách Thuê'), findsOneWidget);
        expect(find.text('Quản Lý'), findsOneWidget);
      });

      testWidgets('LoginScreen fits without overflow at $size scale=$scale', (tester) async {
        await pumpWithViewport(tester, const LoginScreen(), size, textScale: scale);
        expect(find.text('Đăng nhập'), findsOneWidget);
      });

      testWidgets('RoleSelectionScreen fits without overflow at $size scale=$scale', (tester) async {
        await pumpWithViewport(tester, const RoleSelectionScreen(), size, textScale: scale);
        expect(find.text('TroSmart'), findsOneWidget);
      });

      testWidgets('UserAppBar fits without overflow at $size scale=$scale', (tester) async {
        await pumpWithViewport(
          tester,
          const Scaffold(
            appBar: UserAppBar(),
            body: SizedBox.shrink(),
          ),
          size,
          textScale: scale,
        );
      });

      testWidgets('Admin CustomAppBar & CustomBottomNav fit without overflow at $size scale=$scale', (tester) async {
        await pumpWithViewport(
          tester,
          const Scaffold(
            appBar: CustomAppBar(),
            bottomNavigationBar: CustomBottomNav(currentIndex: 0),
            body: SizedBox.shrink(),
          ),
          size,
          textScale: scale,
        );
      });
    }
  }

  testWidgets('TroSmartApp clamps extreme system textScaler to 1.1', (tester) async {
    await pumpWithViewport(
      tester,
      const TroSmartApp(),
      const Size(360, 800),
      textScale: 1.5,
      wrapInMaterialApp: false,
    );
    final element = tester.element(find.byType(LoginScreen));
    final effectiveScale = MediaQuery.textScalerOf(element).scale(10);
    expect(effectiveScale, closeTo(11.0, 0.01));
  });

  testWidgets('ChangePasswordDialog does not overflow on small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final List<FlutterErrorDetails> errors = [];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.exceptionAsString();
      if (!msg.contains('google_fonts') && !msg.contains('allowRuntimeFetching')) {
        errors.add(details);
      }
    };

    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showChangePasswordDialog(ctx),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = oldOnError;
    }

    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(errors.map((e) => e.exceptionAsString()).toList(), isEmpty);
  });
}
