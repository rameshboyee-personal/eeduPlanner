import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/tasks/presentation/screens/task_list_screen.dart';
import 'package:eedu_planner/features/tasks/presentation/stores/task_store.dart';
import 'package:eedu_planner/features/expenses/presentation/stores/expense_store.dart';
import 'theme/app_theme.dart';
import 'core/config.dart';
import 'core/notification_service.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load configuration (assets/config.json) — stubbed for now
  await Config.init();
  runApp(TodoApp());
}

class TodoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TaskStore>(create: (_) => TaskStore(), lazy: true),
        ChangeNotifierProvider<ExpenseStore>(create: (_) => ExpenseStore(), lazy: true),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        scaffoldMessengerKey: NotificationService.messengerKey,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: TaskListScreen(),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppTheme.localizationsDelegates,
        supportedLocales: AppTheme.supportedLocales,
      ),
    );
  }
}
