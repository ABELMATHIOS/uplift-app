import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/app_tokens.dart';

void main() {
  test('the theme uses the design tokens', () {
    expect(AppColors.primary, AppTokens.primary);
    expect(AppColors.bg, AppTokens.background);
    expect(AppColors.error, AppTokens.error);
  });
}
