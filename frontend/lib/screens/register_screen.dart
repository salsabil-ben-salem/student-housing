import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController(), _email = TextEditingController(), _phone = TextEditingController(),
      _pass = TextEditingController(), _confirm = TextEditingController();
  String _role = 'STUDENT';
  bool _loading = false;

  Future<void> _register() async {
    if (_pass.text != _confirm.text) return snack(context, 'Les mots de passe ne correspondent pas');
    setState(() => _loading = true);
    try {
      await Api.auth('/auth/register', {
        'full_name': _name.text, 'email': _email.text, 'phone': _phone.text,
        'password': _pass.text, 'role': _role,
      });
      await Api.loadFavorites();
      tabIndex.value = 0;
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Shell()), (r) => false);
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const Icon(Icons.school, size: 56, color: kLight),
          const Text('Créer un compte', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const Text('Rejoignez Student Housing'),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'STUDENT', label: Text('Étudiant')),
              ButtonSegment(value: 'OWNER', label: Text('Propriétaire')),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
          const SizedBox(height: 16),
          AppField('Nom complet', _name),
          AppField('Email', _email, type: TextInputType.emailAddress),
          AppField('Téléphone', _phone, type: TextInputType.phone),
          AppField('Mot de passe', _pass, obscure: true),
          AppField('Confirmer le mot de passe', _confirm, obscure: true),
          BigButton('S’inscrire', _loading ? null : _register),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Déjà un compte ? Se connecter')),
        ]),
      );
}
