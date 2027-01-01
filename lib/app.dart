import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/matches/presentation/match_list_screen.dart';

/// Root widget aplikasi GRIDMATCH (Light Mode, Full Landscape).
class GridmatchApp extends StatelessWidget {
  const GridmatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GRIDMATCH',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MatchListScreen(),
    );
  }
}
