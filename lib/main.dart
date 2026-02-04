import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://nwmwfwxbpoejalmdkcsz.supabase.co',
    anonKey: 'sb_publishable_Bi_jYMATyP7lzQjhqbBkrQ_VffPwScr',
  );

  runApp(const ProviderScope(child: App()));

  // ✅ Start deep-link handling AFTER the UI is up
  _startDeepLinks();
}

void _startDeepLinks() {
  final appLinks = AppLinks();

  // ✅ Do not block startup
  Future.microtask(() async {
    try {
      final initialUri = await appLinks.getInitialLink();
      if (initialUri != null) {
        await Supabase.instance.client.auth.getSessionFromUrl(initialUri);
      }
    } catch (e) {
      debugPrint('Initial deep link error: $e');
    }
  });

  // ✅ Listen safely
  appLinks.uriLinkStream.listen((uri) async {
    try {
      await Supabase.instance.client.auth.getSessionFromUrl(uri);
    } catch (e) {
      debugPrint('Deep link stream error: $e');
    }
  });
}
