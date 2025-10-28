import 'dart:convert';
import 'dart:io';

Map<String, dynamic> p25ConfigTemplate(Directory cwd) {
  return {
    "ver": 2,
    "sources": [
      {
        "center": 855434375,
        "rate": 12000000,
        "error": 17500,
        "gain": 0,
        "rfGain": 0,
        "ifGain": 40,
        "bbGain": 16,
        "antenna": "TX/RX",
        "digitalRecorders": 20,
        "analogRecorders": 4,
        "driver": "osmosdr",
        "device": "hackrf=4e3463"
      }
    ],
    "systems": [
      {
        "control_channels": [852725000, 853137500, 853312500, 853575000],
        "type": "p25",
        "digitalLevels": 1,
        "modulation": "qpsk",
        "hideEncrypted": true,
        "talkgroupDisplayFormat": "id_tag",
        "compressWav": true,
        "rrsysid": "7768",
        "rrsiteid": "23033"
      }
    ],
    "logLevel": "info",
    "logColor": "none",
    "captureDir": cwd.absolute.path,
    "logDir": cwd.absolute.path,
    "logFile": true,
    "frequencyFormat": "mhz"
  };
}

File generateConfig() {
  final tempDir = Directory.systemTemp.createTempSync();
  final tempFile = File("${tempDir.absolute.path}/trunk_recorder_config.json");
  tempFile.createSync();
  tempFile.writeAsStringSync(jsonEncode(p25ConfigTemplate(tempDir)));

  return tempFile;
}
