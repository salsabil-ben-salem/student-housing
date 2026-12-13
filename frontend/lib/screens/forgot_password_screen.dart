import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});
  final String email;
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _phone = TextEditingController(), _pass = TextEditingController(), _confirm = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      return snack(context, 'Email et téléphone obligatoires');
    }
    if (_pass.text.length < 6) return snack(context, 'Mot de passe : 6 caractères minimum');
    if (_pass.text != _confirm.text) return snack(context, 'Les mots de passe ne correspondent pas');
    setState(() => _loading = true);
    try {
      await Api.post('/auth/reset-password', {
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'new_password': _pass.text,
      });
      if (!mounted) return;
      snack(context, 'Mot de passe modifié. Connectez-vous.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 32), children: [
        const Icon(Icons.lock_reset_rounded, size: 64, color: kBlue),
        const SizedBox(height: 8),
        const Text('Mot de passe oublié', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Entrez l’email et le téléphone de votre compte, puis choisissez un nouveau mot de passe.',
            style: TextStyle(color: cs.onSurfaceVariant, height: 1.35)),
        const SizedBox(height: 22),
        AppField('Email', _email, icon: Icons.mail_outline, type: TextInputType.emailAddress),
        AppField('Téléphone du compte', _phone, icon: Icons.phone_outlined, type: TextInputType.phone),
        AppField('Nouveau mot de passe', _pass, icon: Icons.lock_outline, obscure: true),
        AppField('Confirmer le mot de passe', _confirm, icon: Icons.lock_outline, obscure: true),
        const SizedBox(height: 6),
        BigButton('Réinitialiser', _loading ? null : _submit, icon: Icons.check_rounded),
      ]),
    );
  }
}
