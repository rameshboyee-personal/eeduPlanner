import 'package:flutter/material.dart';

abstract class BaseFormScreen extends StatefulWidget {
  final String title;
  const BaseFormScreen({Key? key, required this.title}) : super(key: key);
}

abstract class BaseFormScreenState<T extends BaseFormScreen> extends State<T> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
}
