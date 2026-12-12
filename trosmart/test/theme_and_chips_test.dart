import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/main.dart';
import 'package:trosmart/models/admin/tien_ich_model.dart';
import 'package:trosmart/shared/app_theme.dart';
import 'package:trosmart/widgets/common/amenity_filter_chips.dart';

void main() {
  testWidgets('TroSmartApp forces light theme even when device uses dark mode',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const TroSmartApp());
    await tester.pump();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);

    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.light);
    expect(Theme.of(ctx).cardColor, Colors.white);
  });

  testWidgets(
      'AmenityFilterChips stays light and legible in dark system brightness',
      (tester) async {
    final items = [
      TienIchModel(maTienIch: 1, tenTienIch: 'Ban công'),
      TienIchModel(maTienIch: 2, tenTienIch: 'Wifi'),
    ];
    final selected = <int>{2};

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        home: MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return AmenityFilterChips(
                  items: items,
                  selectedIds: selected,
                  onSelected: (id, value) {
                    setState(() {
                      if (value) {
                        selected.add(id);
                      } else {
                        selected.remove(id);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ),
      ),
    );

    final chips = tester.widgetList<FilterChip>(find.byType(FilterChip)).toList();
    expect(chips.length, 2);

    // Unselected chip ("Ban công") uses crisp white background with dark text.
    expect(chips[0].selected, isFalse);
    expect(chips[0].backgroundColor, Colors.white);
    expect(chips[0].labelStyle?.color, const Color(0xFF191622));

    // Selected chip ("Wifi") uses soft lavender background with purple text.
    expect(chips[1].selected, isTrue);
    expect(chips[1].selectedColor, AppTheme.chipSelectedBg);
    expect(chips[1].labelStyle?.color, AppTheme.adminPurple);

    await tester.tap(find.text('Ban công'));
    await tester.pumpAndSettle();
    expect(selected.contains(1), isTrue);
  });
}

