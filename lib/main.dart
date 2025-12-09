import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tramite_front/config/theme/app_theme.dart';
import 'package:tramite_front/presentation/providers/auth_provider.dart';
import 'package:tramite_front/presentation/providers/chat_provider.dart';
import 'package:tramite_front/presentation/providers/profile_provider.dart';
import 'package:tramite_front/presentation/screens/login_screen.dart';
import 'package:tramite_front/presentation/screens/main_screen.dart';

/// Punto de entrada de la aplicación.
void main() {
  runApp(const MainApp());
}

/// Widget principal que configura los proveedores de estado y el tema de la aplicación.
/// También gestiona la navegación inicial basada en el estado de autenticación.
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Configuración de los proveedores de estado (Auth, Chat, Profile)
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme, // Aplica el tema definido
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            // Muestra una pantalla de carga mientras se inicializa la autenticación
            if (auth.isInitializing) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            // Si el usuario está autenticado, va a la pantalla principal
            if (auth.isAuthenticated) {
              return const MainScreen();
            }
            // Si no, muestra la pantalla de inicio de sesión
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
