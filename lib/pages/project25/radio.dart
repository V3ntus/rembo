import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rembo/consts.dart';

final filenameRegex = RegExp(r'^(?<tg>\d+)-(?<start>\d+)_(?<freq>\d+)\.\d-call_(?<call>\d+)\.');

class P25Radio extends StatefulWidget {
  final Directory currentDirectory;
  const P25Radio({super.key, required this.currentDirectory});

  @override
  State<P25Radio> createState() => _P25RadioState();
}

class _P25RadioState extends State<P25Radio> {
  double currentVolume = 1.0;

  late StreamSubscription<FileSystemEvent> dirWatcher;
  Directory get dir => Directory("${widget.currentDirectory.absolute.path}/sys_1/${currentTime.year}/${currentTime.month}/${currentTime.day}");
  List<FileSystemEntity> currentAudioList = [];

  bool callActive = false;
  DateTime currentTime = DateTime.now();
  Timer? timer;
  Map<String, String>? metadata;

  static const radioDisplayStyle = TextStyle(fontFamily: "Courier New");

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(
      Duration(seconds: 1),
      (t) => setState(() {
        currentTime = DateTime.now();
      }),
    );

    dir.createSync(recursive: true);

    dirWatcher = dir.watch(events: FileSystemEvent.create, recursive: true).listen((event) async {
      if (event is FileSystemCreateEvent && !event.isDirectory && event.path.endsWith("wav")) {
        setState(() {
          callActive = true;
          final newPath = event.path.split("/").last;
          metadata = {
            "tg": filenameRegex.firstMatch(newPath)?.namedGroup("tg") ?? "",
            "start": filenameRegex.firstMatch(newPath)?.namedGroup("start") ?? "",
            "freq": filenameRegex.firstMatch(newPath)?.namedGroup("freq") ?? "",
            "call": filenameRegex.firstMatch(newPath)?.namedGroup("call") ?? "",
          };
        });
        currentAudioList = dir.listSync(recursive: true).where((f) => f.path.endsWith(".wav")).toList();
        await audioPlayer.play(DeviceFileSource(event.path));
        setState(() {
          callActive = false;
        });
      }
    });
  }

  @override
  void dispose() {
    dirWatcher.cancel();
    timer?.cancel();
    audioPlayer.stop();
    super.dispose();
  }

  void onVolumeChanged(double value) async {
    setState(() {
      currentVolume = value;
      audioPlayer.setVolume(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: Axis.vertical,
      children: [
        Flexible(
          flex: 3,
          child: Card(
            child: ListView.builder(
              reverse: true,
              itemCount: currentAudioList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  key: Key(currentAudioList[index].path),
                  leading: Icon(Icons.play_arrow),
                  title: Text(
                    currentAudioList[index].path.split("/").last,
                    style: TextStyle(fontSize: 8),
                  ),
                  onTap: () {
                    audioPlayer.play(DeviceFileSource(currentAudioList[index].path));
                  },
                );
              },
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat("HH:mm:ss").format(currentTime)),
                      Icon(
                        (audioPlayer.state == PlayerState.playing) ? Icons.call : Icons.call_end,
                        color: (audioPlayer.state == PlayerState.playing) ? Colors.green : Colors.red,
                      )
                    ],
                  ),
                  Text("Talkgroup: ${metadata?["tg"] ?? ""}", style: radioDisplayStyle),
                  Text("Start: ${DateFormat("HH:mm:ss").format(DateTime.fromMillisecondsSinceEpoch((int.tryParse(metadata?["start"] ?? "") ?? 0) * 1000))}",
                      style: radioDisplayStyle),
                  Text("Freq: ${(double.tryParse(metadata?["freq"] ?? "") ?? 0) / 1000000}", style: radioDisplayStyle),
                  Text("Call: ${metadata?["call"] ?? ""}", style: radioDisplayStyle),
                ],
              ),
            ),
          ),
        ),
        Flexible(
          flex: 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.volume_down),
                    onPressed: currentVolume == 0
                        ? null
                        : () => setState(() {
                              currentVolume = max(0, currentVolume - 0.1);
                            }),
                  ),
                  Slider(
                    value: currentVolume,
                    onChanged: onVolumeChanged,
                    min: 0.0,
                    max: 2.0,
                    divisions: 20,
                    label: "$currentVolume",
                  ),
                  IconButton(
                    icon: Icon(Icons.volume_up),
                    onPressed: currentVolume == 2.0
                        ? null
                        : () => setState(() {
                              currentVolume = min(2.0, currentVolume + 0.1);
                            }),
                  ),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}
