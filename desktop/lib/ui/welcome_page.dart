import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import 'theme.dart';
import 'widgets.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF081A3F), Color(0xFF0E3470), Color(0xFF1B57B8)])),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: AppCard(
                padding: const EdgeInsets.all(30),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(onPressed: app.toggleLang, icon: const Icon(Icons.translate_rounded, size: 18), label: Text(I18n.lang == 'ar' ? 'English' : 'العربية')),
                  ),
                  Center(
                    child: Container(
                      width: 68, height: 68,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF4DA3FF), Color(0xFF1E6BF5)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                      child: const Icon(Icons.precision_manufacturing_rounded, color: Colors.white, size: 38),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(tr('welcome.title'), textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.text)),
                  const SizedBox(height: 6),
                  Text(tr('welcome.sub'), textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.muted, height: 1.5)),
                  const SizedBox(height: 22),
                  TextField(controller: _name, decoration: InputDecoration(labelText: tr('welcome.company'), prefixIcon: const Icon(Icons.business_rounded))),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: tr('welcome.empty'),
                    icon: Icons.rocket_launch_rounded,
                    onTap: () {
                      app.startFresh(comp: _name.text.trim());
                      app.go('dashboard');
                    },
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: tr('welcome.demo'),
                    icon: Icons.science_rounded,
                    outlined: true,
                    onTap: () {
                      if (_name.text.trim().isNotEmpty) app.setCompany(_name.text);
                      app.loadDemo();
                      app.go('dashboard');
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(tr('welcome.note'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.muted)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
