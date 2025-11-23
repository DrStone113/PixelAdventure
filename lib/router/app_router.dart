import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flame/game.dart';
import 'package:ct312h_project/pixel_adventure.dart';
import 'package:ct312h_project/screens/main_menu.dart';
import 'package:ct312h_project/screens/settings_screen.dart';
import 'package:ct312h_project/screens/profile_screen.dart';
import 'package:ct312h_project/screens/achievements_screen.dart';
import 'package:ct312h_project/screens/game_over_screen.dart';
import 'package:ct312h_project/screens/level_completed_screen.dart';
import 'package:ct312h_project/screens/select_level.dart';
import 'package:ct312h_project/screens/character_selection.dart';
import 'package:ct312h_project/screens/pause_menu.dart';

class AppRouter {
  final PixelAdventure game;

  AppRouter(this.game);

  late final GoRouter router = GoRouter(
    initialLocation: '/game',
    routes: [
      GoRoute(
        path: '/game',
        builder: (context, state) => GameWidget(
          game: game,
          overlayBuilderMap: {
            'MainMenu': (BuildContext context, PixelAdventure game) {
              return MainMenu(game: game);
            },
            'GameOver': (context, game) =>
                GameOverScreen(game: game as PixelAdventure),
            'LevelCompleted': (context, game) =>
                LevelCompletedScreen(game: game as PixelAdventure),
            'SelectLevel': (context, game) =>
                SelectLevel(game: game as PixelAdventure),
            'CharacterSelection': (context, game) =>
                CharacterSelection(game: game as PixelAdventure),
            'PauseMenu': (context, game) =>
                PauseMenu(game: game as PixelAdventure),
          },
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: SettingsScreen(game: game),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: ProfileScreen(game: game),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurveTween(curve: Curves.easeInOut).animate(animation)),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: '/achievements',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: AchievementsScreen(game: game),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return ScaleTransition(
              scale: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
        ),
      ),

    ],
  );
}
