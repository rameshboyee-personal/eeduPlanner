import 'package:flutter/material.dart';

class SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onChanged;
  final String? hint;
  const SearchBar({Key? key, required this.controller, required this.onChanged, this.hint}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: hint ?? '', border: OutlineInputBorder()),
      onChanged: onChanged,
    );
  }
}
