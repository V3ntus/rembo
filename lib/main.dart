import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:rembo/consts.dart';
import 'package:rembo/pages/main_menu.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  audioPlayer.setReleaseMode(ReleaseMode.stop);
  runApp(const Rembo());
}

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class Rembo extends StatelessWidget {
  const Rembo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rembo',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const HomePage(title: 'Rembo'),
      navigatorObservers: [routeObserver],
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: MainMenu(),
    );
  }
}
