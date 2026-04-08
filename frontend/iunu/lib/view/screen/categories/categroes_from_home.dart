import 'package:iunu/view/screen/categories/categories_screen.dart';
import 'package:flutter/material.dart';

class CategroesFromHome extends StatelessWidget {
  const CategroesFromHome({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: CategoriesScreen(),
    );
  }
}
