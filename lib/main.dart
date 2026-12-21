import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

// ===== ФУНКЦИЯ ВХОДА ЧЕРЕЗ GITHUB =====
Future<UserCredential?> signInWithGitHub() async {
  final githubProvider = GithubAuthProvider();

  try {
    if (kIsWeb) {
      return await FirebaseAuth.instance.signInWithPopup(githubProvider);
    } else {
      return await FirebaseAuth.instance.signInWithProvider(githubProvider);
    }
  } on FirebaseAuthException catch (e) {
    debugPrint('FirebaseAuthException: code=${e.code}, message=${e.message}');
    return null;
  } catch (e) {
    debugPrint('Ошибка входа через GitHub: $e');
    return null;
  }
}
// ======================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Стартовый экран — FutureBuilder, который проверяет текущего пользователя
      home: const AuthGate(),
    );
  }
}

// ===== ЭКРАН-ЗАГЛУШКА ЗАГРУЗКИ =====
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// ===== FUTUREBUILDER: ПРОВЕРКА ТЕКУЩЕГО ПОЛЬЗОВАТЕЛЯ =====
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<User?> _getCurrentUser() async {
    // Небольшая задержка, чтобы Firebase успел восстановить сессию
    await Future.delayed(const Duration(milliseconds: 300));
    return FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _getCurrentUser(),
      builder: (context, snapshot) {
        // Пока ждём — показываем сплэш
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Если ошибка — показываем экран входа
        if (snapshot.hasError) {
          debugPrint('AuthGate error: ${snapshot.error}');
          return const MyHomePage(title: 'demka krutih percev');
        }

        // Если пользователь уже залогинен — сразу на главный экран
        if (snapshot.hasData && snapshot.data != null) {
          return const HomePage();
        }

        // Иначе — экран входа
        return const MyHomePage(title: 'demka krutih percev');
      },
    );
  }
}

// ===== ЭКРАН ВХОДА =====
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  bool _loading = false;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  Future<void> _handleGitHubSignIn() async {
    setState(() => _loading = true);
    final userCredential = await signInWithGitHub();
    if (!mounted) return;
    setState(() => _loading = false);

    if (userCredential != null && userCredential.user != null) {
      // Переход на главный экран через Navigator
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка входа. Проверьте консоль.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 30),

            // ===== КНОПКА ВХОДА ЧЕРЕЗ GITHUB =====
            ElevatedButton.icon(
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login),
              label: Text(_loading ? 'Вход...' : 'Войти через GitHub'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              onPressed: _loading ? null : _handleGitHubSignIn,
            ),
            // =====================================
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ===== ГЛАВНЫЙ ЭКРАН ПОСЛЕ ВХОДА =====
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const MyHomePage(title: 'demka krutih percev'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Главная'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (user?.photoURL != null)
              CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(user!.photoURL!),
              ),
            const SizedBox(height: 16),
            Text(
              'Привет, ${user?.displayName ?? 'Пользователь'}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(user?.email ?? ''),
          ],
        ),
      ),
    );
  }
}
