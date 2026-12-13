import 'package:flutter/material.dart';
import '../services/api.dart';
import '../widgets/common.dart';
import 'register_screen.dart';
import 'shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(), _pass = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      await Api.auth('/auth/login', {'email': _email.text, 'password': _pass.text});
      await Api.loadFavorites();
      tabIndex.value = 0;
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Shell()));
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 32),
            Icon(Icons.apartment_rounded, size: 72, color: primary),
            Text('Student\nHousing',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary, height: 1.1)),
            const SizedBox(height: 24),
            const Text('Connexion',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Connectez-vous à votre compte', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            AppField('Email', _email, icon: Icons.person_outline, type: TextInputType.emailAddress),
            AppField('Mot de passe', _pass, icon: Icons.lock_outline, obscure: true),
            BigButton('Se connecter', _loading ? null : _login),
            TextButton(
                onPressed: () => snack(context, 'Réinitialisation du mot de passe : non disponible'),
                child: const Text('Mot de passe oublié ?')),
            const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.all(8), child: Text('ou')), Expanded(child: Divider())]),
            const SizedBox(height: 8),
            BigButton('Créer un compte',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                outlined: true),
          ]),
        ),
      );
  }
}
