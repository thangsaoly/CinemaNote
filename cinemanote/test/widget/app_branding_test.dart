import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppLogo renders the bundled branding asset', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: Center(child: AppLogo(size: 104))),
      ),
    );

    final logo = tester.widget<AppLogo>(find.byType(AppLogo));
    expect(logo.size, 104);

    final image = tester.widget<Image>(
      find.descendant(of: find.byType(AppLogo), matching: find.byType(Image)),
    );
    final provider = image.image as AssetImage;
    expect(provider.assetName, 'assets/branding/cinemanote_logo.png');
    expect(tester.takeException(), isNull);
  });
}
