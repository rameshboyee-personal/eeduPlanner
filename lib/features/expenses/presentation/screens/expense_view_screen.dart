import 'package:flutter/material.dart';
import 'package:eedu_planner/features/expenses/domain/expense.dart';

class ExpenseViewScreen extends StatelessWidget {
  final Expense expense;
  ExpenseViewScreen({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Expense')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ${expense.amount.toStringAsFixed(2)} ${expense.currency}'),
            SizedBox(height: 8),
            Text('Category: ${expense.categoryId}'),
            SizedBox(height: 8),
            Text('Date: ${expense.date.toIso8601String()}'),
            SizedBox(height: 8),
            Text('Notes: ${expense.notes ?? '-'}'),
          ],
        ),
      ),
    );
  }
}
