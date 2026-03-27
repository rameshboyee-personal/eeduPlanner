import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/expenses/data/models/expense_model.dart';
import 'package:eedu_planner/features/expenses/presentation/stores/expense_store.dart';

class ExpenseFormScreen extends StatefulWidget {
  final ExpenseModel? initial;
  ExpenseFormScreen({this.initial});

  @override
  _ExpenseFormScreenState createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: widget.initial?.amount.toString() ?? '');
    _categoryCtrl = TextEditingController(text: widget.initial?.categoryId ?? '');
    _notesCtrl = TextEditingController(text: widget.initial?.notes ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _categoryCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // avoid listening for rebuilds in the form; use read when invoking actions
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Add Expense' : 'Edit Expense')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _amountCtrl, decoration: InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.numberWithOptions(decimal: true), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: _categoryCtrl, decoration: InputDecoration(labelText: 'Category'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: _notesCtrl, decoration: InputDecoration(labelText: 'Notes')),
              SizedBox(height: 16),
              ElevatedButton(
                child: Text('Save'),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final model = ExpenseModel(
                    id: widget.initial?.id ?? '',
                    amount: double.tryParse(_amountCtrl.text) ?? 0.0,
                    currency: widget.initial?.currency ?? 'USD',
                    categoryId: _categoryCtrl.text,
                    notes: _notesCtrl.text,
                    date: widget.initial?.date ?? DateTime.now(),
                    receiptUrl: widget.initial?.receiptUrl,
                    createdAt: widget.initial?.createdAt ?? DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  if (widget.initial == null) await Provider.of<ExpenseStore>(context, listen: false).createExpense(model);
                  else await Provider.of<ExpenseStore>(context, listen: false).updateExpense(model);
                  Navigator.of(context).pop();
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
