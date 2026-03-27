import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:eedu_planner/features/expenses/presentation/stores/expense_store.dart';
import 'package:eedu_planner/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:eedu_planner/features/expenses/presentation/screens/expense_view_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  @override
  _ExpenseListScreenState createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseStore>(context, listen: false).loadExpenses(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: RefreshIndicator(
        onRefresh: () => Provider.of<ExpenseStore>(context, listen: false).loadExpenses(refresh: true),
        child: Consumer<ExpenseStore>(builder: (_, s, __) {
          if (s.loading && s.expenses.isEmpty) {
            return ListView.separated(
              itemCount: 6,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: ListTile(
                  title: Container(height: 14, color: Colors.white),
                  subtitle: Container(height: 12, color: Colors.white, margin: const EdgeInsets.only(top: 8)),
                ),
              ),
            );
          }
          if (s.expenses.isEmpty) return const Center(child: Text('No expenses'));
          return ListView.builder(
            itemCount: s.expenses.length + (s.hasMore ? 1 : 0),
            itemBuilder: (ctx, i) {
              if (i >= s.expenses.length) {
                s.loadMore();
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final e = s.expenses[i];
              return ListTile(
                title: Text('${e.categoryId} • ${e.amount.toStringAsFixed(2)} ${e.currency}'),
                subtitle: Text(e.notes ?? ''),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExpenseViewScreen(expense: e))),
                onLongPress: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExpenseFormScreen(initial: null))),
              );
            },
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExpenseFormScreen()));
        },
      ),
    );
  }
}
