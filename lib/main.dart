import 'package:flutter/material.dart';
import 'package:hiro_app/db/DbHelper.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/pages/block.dart';
import 'package:hiro_app/pages/profile.dart';
import 'package:hiro_app/pages/stats.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbHelper.instance.db;
  await LanguageHandler.instance.init();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageHandler.instance,
      builder: (context, _) => MaterialApp(
        builder: (context, child)=>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
        title: 'Hiro',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.white),
        ),
        home: const MyHomePage(
          title: 'Hiro',
        ),
      )
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  static const TextStyle optionStyle = TextStyle(
    fontSize: 30,
    fontWeight: .bold,
  );




  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  static const List<Widget> _pages = <Widget>[
    BlockPage(),
    StatsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {

    final LanguageHandler lang = LanguageHandler.instance;
    return ListenableBuilder(
      listenable: LanguageHandler.instance,
      builder: (BuildContext context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: Text(widget.title),
          ),
            body: IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
          bottomNavigationBar: BottomNavigationBar(
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.shield),
                label: lang.text('block_page_label'),
                backgroundColor: Colors.grey,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.stacked_bar_chart),
                label: lang.text('stats_page_label'),
                backgroundColor: Colors.grey,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: lang.text('profile_page_label'),
                backgroundColor: Colors.grey,
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.orange,
            onTap: _onItemTapped,
          ),
        );
      },);
  }
}
