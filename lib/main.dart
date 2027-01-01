import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads.dart';
import 'app_state.dart';
import 'models/duaa_model.dart';
import 'ornament.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final duas = await DuaaModel.loadAll();
  final state = AppState(prefs, duas);
  if (_scene != null) {
    state.setThemeMode(_scene == 'dark' ? ThemeMode.dark : ThemeMode.light);
  }
  runApp(AtharApp(state: state));
  Ads.init();
}

/// وضع تصوير لقطات المتجر على المحاكي (يُفعَّل فقط عند البناء بـ --dart-define=SCENE).
const String? _scene =
    bool.hasEnvironment('SCENE') ? String.fromEnvironment('SCENE') : null;

class AtharApp extends StatelessWidget {
  const AtharApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'أثر الدعاء',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: state.themeMode,
        home: MainShell(state: state),
      ),
    );
  }
}

/// الشاشة الحاضنة مع شريط التنقل السفلي.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.state});

  final AppState state;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = _scene == 'categories' ? 1 : 0;

  @override
  void initState() {
    super.initState();
    if (_scene != 'duaa' && _scene != 'share') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final duaa = widget.state.duas.firstWhere((d) => d.id == 'q_2_286');
      _scene == 'duaa' ? openDuaa(context, widget.state, duaa) : openShare(context, duaa);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) => _buildShell(context),
    );
  }

  Widget _buildShell(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: [
              HomeScreen(state: state),
              CategoriesScreen(state: state),
              FavoritesScreen(state: state),
              SearchScreen(state: state),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Ads.banner(),
          Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Material(
            elevation: 4,
            shape: const IslamicBorder(corner: 20),
            clipBehavior: Clip.antiAlias,
            // Builder: لازم سياق من تحت SafeArea حتى لا يُحسب الحشو السفلي مرتين.
            child: Builder(
              builder: (context) => NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _index = i);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'الرئيسية',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    selectedIcon: Icon(Icons.grid_view_rounded),
                    label: 'الأقسام',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.favorite_border),
                    selectedIcon: Icon(Icons.favorite),
                    label: 'المفضلة',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.search),
                    label: 'البحث',
                  ),
                ],
              ),
            ),
          ),
        ),
        ]),
      ),
    );
  }
}
