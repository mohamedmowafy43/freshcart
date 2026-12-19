import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'models/app_user.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';

void main() async {
  // Needed because we read saved data before runApp().
  WidgetsFlutterBinding.ensureInitialized();
  final user = await AuthService.getCurrentUser();
  runApp(FreshCartApp(user: user));
}

class FreshCartApp extends StatelessWidget {
  final AppUser? user; // null = nobody is logged in

  const FreshCartApp({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshCart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: user == null ? const LoginScreen() : MainScreen(user: user!),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
      },
    );
  }
}
