import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'shell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<dynamic> _future = Api.get('/users/me');

  Future<void> _edit(Map<String, dynamic> u) async {
    final name = TextEditingController(text: '${u['full_name']}');
    final phone = TextEditingController(text: u['phone']?.toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Modifier mon profil'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [AppField('Nom complet', name), AppField('Téléphone', phone, type: TextInputType.phone)]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.put('/users/me', {'full_name': name.text.trim(), 'phone': phone.text.trim()});
      setState(() { _future = Api.get('/users/me'); });
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  Future<void> _password() async {
    final pass = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Changer le mot de passe'),
        content: AppField('Nouveau mot de passe (6 caractères min.)', pass, obscure: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.put('/users/me', {'password': pass.text});
      if (mounted) snack(context, 'Mot de passe modifié');
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  Widget _item(IconData i, String t, VoidCallback f) =>
      ListTile(leading: Icon(i, color: kLight), title: Text(t), trailing: const Icon(Icons.chevron_right), onTap: f);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mon Profil'), centerTitle: true),
        body: FutureBuilder<dynamic>(
          future: _future,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (s.hasError) return Center(child: Text(Api.message(s.error!)));
            final u = s.data as Map<String, dynamic>;
            return ListView(padding: const EdgeInsets.all(16), children: [
              const CircleAvatar(radius: 44, backgroundColor: kBlue, child: Icon(Icons.person, size: 48, color: Colors.white)),
              const SizedBox(height: 8),
              Text('${u['full_name']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(u['role'] == 'OWNER' ? 'Propriétaire' : 'Étudiant', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ListTile(leading: const Icon(Icons.email_outlined), title: Text('${u['email']}')),
              if (u['phone'] != null) ListTile(leading: const Icon(Icons.phone_outlined), title: Text('${u['phone']}')),
              _item(Icons.person_outline, 'Modifier mon profil', () => _edit(u)),
              _item(Icons.lock_outline, 'Changer mot de passe', _password),
              if (Api.role == 'OWNER') _item(Icons.list_alt, 'Mes annonces', () => tabIndex.value = 1) else _item(Icons.favorite_border, 'Mes favoris', () => tabIndex.value = 1),
              _item(Icons.dark_mode_outlined, 'Paramètres (mode sombre)', () => Navigator.push(c, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                onPressed: () async {
                  await Api.logout();
                  Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
                },
                child: const Text('Se déconnecter'),
              ),
            ]);
          },
        ),
      );
}
