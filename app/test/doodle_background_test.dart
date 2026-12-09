import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_theme.dart';
import 'package:save_it/core/theme/doodle_background.dart';

void main() {
  testWidgets('the terracotta doodle sits behind a plain card', (tester) async {
    final theme = buildAppTheme();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        builder: (context, child) => DoodleBackground(child: child!),
        home: const Scaffold(body: Card(child: Text('Croissant'))),
      ),
    );

    final background = tester.widget<DecoratedBox>(
      find.byType(DecoratedBox).first,
    );
    final image = background.decoration as BoxDecoration;
    final decorationImage = image.image!;
    expect(image.color, AppColors.background);
    expect(
      (decorationImage.image as AssetImage).assetName,
      DoodleBackground.tileAsset,
    );
    expect(decorationImage.opacity, DoodleBackground.opacity);
    expect(decorationImage.scale, 2);
    expect(theme.scaffoldBackgroundColor, Colors.transparent);
    expect(theme.dialogTheme.backgroundColor, AppColors.surface);
    expect(theme.bottomSheetTheme.backgroundColor, AppColors.surface);
    expect(theme.cardTheme.color, AppColors.surface);
    expect(find.text('Croissant'), findsOneWidget);
  });
}
