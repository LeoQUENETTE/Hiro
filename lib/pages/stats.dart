import 'package:flutter/material.dart';
import 'package:hiro_app/db/LanguageHandler.dart';

class StatsPage extends StatefulWidget{
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage>{
  final LanguageHandler lh = LanguageHandler.instance;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(child: Text(lh.text('stats_page_label')))
    );
  }
}