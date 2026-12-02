import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/main.dart';
import 'package:myanime_1/services/auth_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/services/theme_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final authService = AuthService(prefs);
    final favouritesService = FavouritesService(prefs, authService);
    final themeService = ThemeService(prefs);

    await tester.pumpWidget(MyApp(
      authService: authService,
      favouritesService: favouritesService,
      themeService: themeService,
    ));

    expect(find.text('Welcome to MyAnime'), findsOneWidget);
  });
}
