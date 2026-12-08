// M0 connection check: proves the Flutter app can reach your Supabase project.
// Run with:  flutter run --dart-define-from-file=env.json
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Read from env.json at build time, so keys never sit in the source code.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const MaterialApp(home: ConnectionCheckScreen()));
}

class ConnectionCheckScreen extends StatelessWidget {
  const ConnectionCheckScreen({super.key});

  Future<String> _check() async {
    // RLS is on and there are no policies yet, so this returns 0 rows.
    // Getting an empty list (not an error) means the connection works.
    final rows = await Supabase.instance.client.from('students').select('id');
    return 'Connected to Supabase. Students visible to the app: ${rows.length} '
        '(0 is expected until M1 adds access rules).';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bimbel App: M0 check')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder<String>(
            future: _check(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const CircularProgressIndicator();
              }
              if (snapshot.hasError) {
                return Text('Connection failed:\n${snapshot.error}');
              }
              return Text(snapshot.data!, textAlign: TextAlign.center);
            },
          ),
        ),
      ),
    );
  }
}
