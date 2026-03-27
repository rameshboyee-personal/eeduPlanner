import 'package:flutter/material.dart';

abstract class BaseListScreen<T> extends StatelessWidget {
  final String title;
  const BaseListScreen({Key? key, required this.title}) : super(key: key);

  Widget buildList(BuildContext context, List<T> items);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Builder(builder: (c) => buildList(c, [])),
    );
  }
}
