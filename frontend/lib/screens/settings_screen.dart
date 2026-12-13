import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mode Sombre')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Icon(Icons.nightlight_round, size: 56),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: themeMode,
              builder: (_, m, __) => SwitchListTile(
                title: const Text('Activer le mode sombre'),
                subtitle: const Text('pour une meilleure expérience'),
                value: m == ThemeMode.dark,
                onChanged: (v) {
                  themeMode.value = v ? ThemeMode.dark : ThemeMode.light;
                  Api.saveDark(v);
                },
              ),
            ),
            const Spacer(),
            BigButton('Enregistrer', () => Navigator.pop(context)),
          ]),
        ),
      );
}
