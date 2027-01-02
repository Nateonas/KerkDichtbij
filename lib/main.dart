import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'favorite_churches_controller.dart';
import 'home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(MyApp(favorites: FavoriteChurchesController(preferences)));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.favorites});

  final FavoriteChurchesController favorites;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KerkDichtbij',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff1b5e20)),
        useMaterial3: true,
        visualDensity: VisualDensity.comfortable,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(toolbarHeight: 72),
      ),
      home: HomeScreen(favorites: favorites),
    );
  }
}
