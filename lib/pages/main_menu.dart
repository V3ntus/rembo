import 'package:flutter/material.dart';
import 'package:rembo/consts.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      padding: const EdgeInsets.all(20),
      children: navOptions.map((NavOption nav) {
        return FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: nav.builder,
                ),
              );
            },
            child: Wrap(
              direction: Axis.vertical,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  nav.icon,
                  size: 36,
                ),
                Text(nav.name),
              ],
            ));
      }).toList(),
    );
  }
}
