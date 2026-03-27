import 'package:flutter/material.dart' hide SearchBar;
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/tasks/presentation/stores/task_store.dart';
import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/localization/app_localizations.dart';
import 'package:eedu_planner/presentation/screens/dashboard_screen.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../presentation/widgets/custom_button.dart';
import '../../../../../presentation/widgets/search_bar.dart';
import '../../../../../presentation/widgets/route_transitions.dart';
import 'package:eedu_planner/features/expenses/presentation/screens/expense_list_screen.dart';
import 'task_form_screen.dart';
import 'task_view_screen.dart';

class TaskListScreen extends StatefulWidget {
  TaskListScreen({Key? key}) : super(key: key);

  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskStore>(context, listen: false).loadTasks(refresh: true);
    });
  }

  void _onScroll() {
    final store = Provider.of<TaskStore>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      store.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final store = Provider.of<TaskStore>(context, listen: false);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.tasksTitle)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(child: Text(loc.appTitle, style: Theme.of(context).textTheme.titleMedium), decoration: BoxDecoration(color: Theme.of(context).primaryColor)),
            ListTile(
              leading: Icon(Icons.list),
              title: Text(loc.tasksTitle),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: Icon(Icons.attach_money),
              title: Text('Expenses'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExpenseListScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text(loc.dashboard),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(child: Text(loc.tasksTitle, style: Theme.of(context).textTheme.titleLarge)),
            CustomButton(label: loc.newTask, onPressed: () => Navigator.of(context).push(fadeRoute(TaskFormScreen()))),
            const SizedBox(width: 8),
            CustomButton(label: loc.dashboard, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardScreen()))),
          ]),
          SizedBox(height: 12),
            Row(children: [
            Expanded(child: SearchBar(controller: _searchController, onChanged: (q) => store.setQuery(q), hint: loc.searchHint)),
            const SizedBox(width: 8),
            Consumer<TaskStore>(builder: (_, s, __) {
              return DropdownButton<TaskStatus?>(
                value: s.filterStatus,
                hint: Text(loc.statusLabel),
                items: [null, ...TaskStatus.values]
                    .map((st) => DropdownMenuItem<TaskStatus?>(value: st, child: Text(st == null ? loc.allLabel : st.toString().split('.').last)))
                    .toList(),
                onChanged: (v) => s.setStatusFilter(v),
              );
            }),
            const SizedBox(width: 8),
            IconButton(onPressed: () async {
              final from = await showDatePicker(context: context, initialDate: DateTime.now().subtract(const Duration(days: 30)), firstDate: DateTime(2000), lastDate: DateTime(2100));
              final to = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
              Provider.of<TaskStore>(context, listen: false).setDateRange(from, to);
            }, icon: const Icon(Icons.date_range)),
          ]),
          SizedBox(height: 12),
          Expanded(
            child: Consumer<TaskStore>(builder: (_, s, __) => _buildList(context, s)),
          )
        ]),
      ),
    );
  }

  Widget _buildList(BuildContext context, TaskStore store) {
    final loc = AppLocalizations.of(context)!;
    if (store.loading && store.tasks.isEmpty) return _buildShimmer();
    if (store.error != null && store.tasks.isEmpty) return Center(child: Text('${loc.somethingWrong} ${store.error}'));
    if (store.tasks.isEmpty) return Center(child: Text(loc.noTasks));

    return ListView.separated(
      controller: _scrollController,
      itemCount: store.tasks.length + (store.hasMore ? 1 : 0),
      separatorBuilder: (_, __) => Divider(height: 1),
      itemBuilder: (context, idx) {
        if (idx >= store.tasks.length) {
          return Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()));
        }
        final t = store.tasks[idx];
        return ListTile(
          title: Hero(tag: 'task-title-${t.id}', child: Material(type: MaterialType.transparency, child: Text(t.title, style: Theme.of(context).textTheme.bodyMedium))),
          subtitle: Text(t.description),
          trailing: Text(t.status.toString().split('.').last),
          onTap: () => Navigator.of(context).push(slideRoute(TaskViewScreen(task: t))),
        );
      },
    );
  }

  Widget _buildShimmer() => ListView.separated(
        itemCount: 6,
        separatorBuilder: (_, __) => Divider(height: 1),
        itemBuilder: (context, idx) => Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: ListTile(title: Container(height: 16, color: Colors.white), subtitle: Container(height: 12, color: Colors.white)),
        ),
      );

  @override
  bool get wantKeepAlive => true;
}
