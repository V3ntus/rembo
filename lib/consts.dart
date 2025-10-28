import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:rembo/pages/project_25.dart';

final ansiEscapeRegex = RegExp(r'\x1B(?:[@-Z\\-_]|\[[0-?]*[ -/]*[@-~])');

final audioPlayer = AudioPlayer();

final class NavOption {
  final String name;
  final IconData icon;
  final Widget Function(BuildContext context) builder;

  NavOption({required this.name, required this.icon, required this.builder});
}

List<NavOption> navOptions = [
  NavOption(
    name: 'P25',
    icon: Icons.policy,
    builder: (context) => Project25(),
  )
];

enum SharedPreferenceKeys {
  p25ConfigTemplate(key: "P25_CONFIG_TEMPLATE");

  final String key;

  const SharedPreferenceKeys({required this.key});
}
