import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:tramite_front/config/theme/app_theme.dart';
import 'package:tramite_front/presentation/providers/auth_provider.dart';
import 'package:tramite_front/presentation/screens/chat_screen.dart';
import 'package:tramite_front/presentation/screens/login_screen.dart';
import 'package:tramite_front/presentation/screens/profile_screen.dart';

/// Pantalla principal que estructura la navegación de la app (appbar, drawer).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Pantallas disponibles
  final List<Widget> _screens = [const ChatScreen(), const ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Redirige al login si no está autenticado ni es invitado
    if (!authProvider.isAuthenticated && !authProvider.isGuest) {
      return const LoginScreen();
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icon/icon.svg',
              height: 24,
              width: 24,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _selectedIndex == 0 ? 'Mi Trámite Fácil' : 'Mi Perfil',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              accountName: Text(authProvider.username ?? 'Invitado'),
              accountEmail: Text(
                authProvider.isGuest ? 'Modo Invitado' : 'Usuario Registrado',
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SvgPicture.asset(
                    'assets/icon/icon.svg',
                    colorFilter: const ColorFilter.mode(
                      AppTheme.primaryDark,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Chat'),
              selected: _selectedIndex == 0,
              selectedColor: AppTheme.primaryTeal,
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            if (!authProvider.isGuest)
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Perfil'),
                selected: _selectedIndex == 1,
                selectedColor: AppTheme.primaryTeal,
                onTap: () {
                  setState(() => _selectedIndex = 1);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: _screens[_selectedIndex],
    );
  }
}
