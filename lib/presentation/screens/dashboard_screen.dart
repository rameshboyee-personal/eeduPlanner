import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/tasks/presentation/stores/task_store.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = Provider.of<TaskStore>(context);
    final loc = AppLocalizations.of(context)!;
    final total = store.tasks.length;
    final completed = store.tasks.where((t) => t.status.toString().contains('completed')).length;
    final pending = store.tasks.where((t) => t.status.toString().contains('pending')).length;
    return Scaffold(
      appBar: AppBar(title: Text(loc.dashboard)),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            _infoCard(loc.totalLabel, total.toString()),
            _infoCard(loc.completedLabel, completed.toString()),
            _infoCard(loc.pendingLabel, pending.toString()),
          ]),
          const SizedBox(height: 12),
          Expanded(child: store.loading ? _buildShimmerDashboard() : _buildCharts(store))
        ]),
      ),
    );
  }

  Widget _buildShimmerDashboard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(children: [
        Row(children: [
          Expanded(child: Card(child: Container(height: 60, color: Colors.white))),
          Expanded(child: Card(child: Container(height: 60, color: Colors.white))),
          Expanded(child: Card(child: Container(height: 60, color: Colors.white))),
        ]),
        const SizedBox(height: 12),
        Container(height: 200, color: Colors.white),
        const SizedBox(height: 12),
        Container(height: 200, color: Colors.white),
      ]),
    );
  }

  Widget _infoCard(String label, String value) => Expanded(
        child: Card(child: Padding(padding: EdgeInsets.all(12), child: Column(children: [Text(label), SizedBox(height: 8), Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]))),
      );

  Widget _buildCharts(TaskStore store) {
    final counts = {
      'pending': store.tasks.where((t) => t.status.toString().contains('pending')).length,
      'inProgress': store.tasks.where((t) => t.status.toString().contains('inProgress') || t.status.toString().contains('inProgress')).length,
      'completed': store.tasks.where((t) => t.status.toString().contains('completed')).length,
    };
    return Column(children: [
      SizedBox(height: 200, child: PieChart(PieChartData(sections: counts.entries.map((e) => PieChartSectionData(value: e.value.toDouble(), title: '${e.key}: ${e.value}')).toList()))),
      SizedBox(height: 12),
      SizedBox(height: 200, child: BarChart(BarChartData(barGroups: counts.entries.map((e) => BarChartGroupData(x: counts.keys.toList().indexOf(e.key), barRods: [BarChartRodData(toY: e.value.toDouble())])).toList()))),
    ]);
  }
}
