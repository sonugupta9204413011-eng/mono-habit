import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'state/habit_controller.dart';
import 'theme/mono_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = HabitController();
  controller.load();
  runApp(MonoApp(controller: controller));
}

class MonoApp extends StatelessWidget {
  const MonoApp({super.key, required this.controller});
  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Mono',
            debugShowCheckedModeBanner: false,
            theme: MonoTheme.light(),
            darkTheme: MonoTheme.dark(),
            themeMode: controller.settings.themeMode,
            home: controller.isLoaded
                ? const HomeShell()
                : const _SplashScreen(),
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.monoInk,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.check_rounded,
                color: context.monoBg,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'MONO',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    letterSpacing: 5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
