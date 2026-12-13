import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'messages_screen.dart';
import 'my_properties_screen.dart';
import 'profile_screen.dart';

final tabIndex = ValueNotifier<int>(0);

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Api.refreshUnread();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => Api.refreshUnread());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owner = Api.role == 'OWNER';
    final pages = <Widget>[
      const HomeScreen(),
      owner ? const MyPropertiesScreen() : const FavoritesScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (_, i, __) => Scaffold(
        body: pages[i],
        bottomNavigationBar: ValueListenableBuilder<int>(
          valueListenable: Api.unread,
          builder: (_, n, __) => NavigationBar(
            selectedIndex: i,
            onDestinationSelected: (v) => tabIndex.value = v,
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
              owner
                  ? const NavigationDestination(icon: Icon(Icons.list_alt), label: 'Annonces')
                  : const NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favoris'),
              NavigationDestination(
                  icon: Badge(label: Text('$n'), isLabelVisible: n > 0, child: const Icon(Icons.chat_bubble_outline)),
                  selectedIcon: Badge(label: Text('$n'), isLabelVisible: n > 0, child: const Icon(Icons.chat_bubble)),
                  label: 'Messages'),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
