import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api.dart';
import 'login_screen.dart';
import 'shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final wait = Future.delayed(const Duration(seconds: 2));
    final ok = await Api.validateSession();
    if (ok) await Api.loadFavorites();
    await wait;
    if (!mounted) return;
    tabIndex.value = 0;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => ok ? const Shell() : const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: Stack(children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                height: 220,
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kBlue, kLight])),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 140,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, kLight.withValues(alpha: 0.35)])),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final s in [48.0, 72.0, 56.0, 84.0, 52.0, 64.0])
                    Icon(Icons.apartment_rounded, size: s, color: kBlue.withValues(alpha: 0.25)),
                ],
              ),
            ),
          ),
          const Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.apartment_rounded, size: 96, color: kBlue),
              SizedBox(height: 8),
              Text('Student\nHousing',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: kBlue, height: 1.05)),
              SizedBox(height: 12),
              Text('Trouvez votre logement idéal\nen Tunisie',
                  textAlign: TextAlign.center, style: TextStyle(color: kBlue, fontSize: 16)),
              SizedBox(height: 32),
              CircularProgressIndicator(color: kBlue),
            ]),
          ),
        ]),
      );
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path()..lineTo(0, size.height * 0.75);
    p.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height * 0.8);
    p.quadraticBezierTo(size.width * 0.8, size.height * 0.55, size.width, size.height * 0.8);
    p.lineTo(size.width, 0);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
