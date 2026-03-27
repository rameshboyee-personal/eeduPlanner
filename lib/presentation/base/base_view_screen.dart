import 'package:flutter/material.dart';

abstract class BaseViewScreen extends StatelessWidget {
  final String title;
  const BaseViewScreen({Key? key, required this.title}) : super(key: key);

  Widget buildView(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: buildView(context),
    );
  }
}
