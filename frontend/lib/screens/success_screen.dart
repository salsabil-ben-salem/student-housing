import 'package:flutter/material.dart';
import '../widgets/common.dart';
import 'shell.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const CircleAvatar(radius: 48, backgroundColor: Colors.green, child: Icon(Icons.check, size: 56, color: Colors.white)),
              const SizedBox(height: 24),
              const Text('Annonce publiée !', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Votre annonce a été publiée avec succès.'),
              const SizedBox(height: 32),
              BigButton('Voir mes annonces', () {
                tabIndex.value = 1;
                Navigator.popUntil(context, (r) => r.isFirst);
              }),
            ]),
          ),
        ),
      );
}
