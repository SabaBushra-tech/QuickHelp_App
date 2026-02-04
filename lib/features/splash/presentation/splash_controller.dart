import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SplashNext { home, login }

class SplashState {
  final bool isLoading;
  final String? error;
  final SplashNext? next;

  const SplashState({required this.isLoading, this.error, this.next});

  SplashState copyWith({bool? isLoading, String? error, SplashNext? next}) {
    return SplashState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      next: next ?? this.next,
    );
  }

  static const loading = SplashState(isLoading: true);
}

class SplashController extends StateNotifier<SplashState> {
  SplashController() : super(SplashState.loading);

  Future<void> init() async {
    state = SplashState.loading;

    final startedAt = DateTime.now();

    try {
      // 1) Check session from Supabase
      final session = Supabase.instance.client.auth.currentSession;

      // 2) Enforce "max 3 seconds" but also allow quick init
      final elapsed = DateTime.now().difference(startedAt);
      const max = Duration(seconds: 3);
      if (elapsed < max) {
        // If you want a minimum delay feel: use Duration(milliseconds: 1200) instead.
        await Future.delayed(max - elapsed);
      }

      final next = (session != null) ? SplashNext.home : SplashNext.login;
      state = state.copyWith(isLoading: false, next: next);
    } catch (e) {
      state = SplashState(isLoading: false, error: e.toString());
    }
  }
}

final splashControllerProvider =
    StateNotifierProvider<SplashController, SplashState>((ref) {
      return SplashController();
    });
