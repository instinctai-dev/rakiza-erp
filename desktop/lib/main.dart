import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'core/app_state.dart';
import 'core/db.dart';
import 'core/i18n.dart';
import 'selftest.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';
import 'ui/welcome_page.dart';

Future<void> main(List<String> argv) async {
  WidgetsFlutterBinding.ensureInitialized();
  final args = LaunchArgs(argv);
  final app = AppState(args);
  runApp(RakizaApp(app: app));
  try {
    await app.init();
  } catch (e, st) {
    if (args.has('selftest') || args.has('shot')) {
      File(args['out'] ?? 'error.txt').writeAsStringSync('INIT FAILED: $e\n$st');
      exit(2);
    }
    rethrow;
  }
  if (args.has('selftest')) {
    final res = await runSelfTest(app);
    File(args['out'] ?? 'selftest.txt').writeAsStringSync(res.log);
    exit(res.ok ? 0 : 1);
  }
}

class RakizaApp extends StatefulWidget {
  const RakizaApp({super.key, required this.app});
  final AppState app;
  @override
  State<RakizaApp> createState() => _RakizaAppState();
}

class _RakizaAppState extends State<RakizaApp> {
  final _shot = GlobalKey();
  bool _shotScheduled = false;

  void _maybeShot() {
    final a = widget.app;
    if (!a.args.has('shot') || _shotScheduled || !a.ready) return;
    _shotScheduled = true;
    Future.delayed(const Duration(milliseconds: 2500), () async {
      try {
        final b = _shot.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1.0);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        atomicWrite(a.args['shot']!, data!.buffer.asUint8List());
        exit(0);
      } catch (e) {
        File('${a.args['shot']}.err.txt').writeAsStringSync('$e');
        exit(3);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.app,
      builder: (context, _) {
        final a = widget.app;
        if (!a.ready) {
          return const MaterialApp(debugShowCheckedModeBanner: false, home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        _maybeShot();
        final home = AppScope(
          state: a,
          child: Directionality(
            textDirection: I18n.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: a.mode == 'unset' ? const WelcomePage() : const Shell(),
          ),
        );
        Widget app = MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Rakiza ERP',
          theme: buildTheme(a.dark),
          locale: Locale(a.lang),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          builder: (context, child) => AppScope(state: a, child: Directionality(textDirection: I18n.rtl ? TextDirection.rtl : TextDirection.ltr, child: child!)),
          home: home,
        );
        if (a.args.has('shot')) {
          app = RepaintBoundary(key: _shot, child: SizedBox(width: 1440, height: 900, child: app));
          app = Directionality(textDirection: TextDirection.ltr, child: FittedBox(fit: BoxFit.contain, child: app));
        }
        return app;
      },
    );
  }
}
