// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Todo Desktop';

  @override
  String get taskSaved => 'Task saved successfully';

  @override
  String get taskUpdated => 'Task updated successfully';

  @override
  String get taskDeleted => 'Task deleted successfully';

  @override
  String get networkError => 'Network error. Check your connection.';

  @override
  String get requestTimedOut => 'Request timed out. Please try again.';

  @override
  String get serverError => 'Server error. Please try again later.';

  @override
  String get somethingWrong => 'Something went wrong. Please try again';

  @override
  String get noTasks => 'No tasks found';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get newTask => 'New Task';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get searchHint => 'Search tasks';

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get pickDate => 'Pick Date';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get statusLabel => 'Status';

  @override
  String get deadlineLabel => 'Deadline';

  @override
  String get totalLabel => 'Total';

  @override
  String get completedLabel => 'Completed';

  @override
  String get pendingLabel => 'Pending';

  @override
  String get allLabel => 'All';
}
