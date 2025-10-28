import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rembo/main.dart';
import 'package:rembo/pages/project25/radio.dart';
import 'package:rembo/pages/project25/utils.dart';
import 'package:rembo/worker.dart';

final timestampRegex = RegExp(r'\[\d{4}-\d{1,2}-\d{1,2}\s\d{1,2}:\d{1,2}:\d{1,2}\.\d+\]');

class Project25 extends StatefulWidget {
  const Project25({super.key});

  @override
  State<Project25> createState() => _Project25State();
}

class _Project25State extends State<Project25> with RouteAware, TickerProviderStateMixin {
  bool _isPopping = false;
  Worker? _worker;

  final config = generateConfig();

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void messageQueueListener() {
    if (mounted && _tabController.index == 1) {
      setState(() {});
    }
  }

  void init() {
    print("Generated temp config: ${config.parent}");
    _worker = Worker(() async {
      return await Process.start(
        "trunk-recorder",
        [
          "-c",
          config.absolute.path,
        ],
      );
    }, onClose: () {
      config.parent.deleteSync(recursive: true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    _worker?.messageQueue.removeListener(messageQueueListener);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() {
    init();
    _worker!.messageQueue.addListener(messageQueueListener);
  }

  Future<bool> _handlePop() async {
    if (_isPopping) return false;
    _isPopping = true;

    try {
      if (_worker != null) {
        await _worker?.close();
      }
      return true;
    } catch (e) {
      setState(() {
        _isPopping = false;
      });
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text("Closing Project 25"),
            content: Wrap(
              children: [
                Text("Waiting for trunk-recorder to close..."),
                LinearProgressIndicator(),
              ],
            ),
          ),
        );

        final shouldPop = await _handlePop();
        if (shouldPop && context.mounted) {
          SchedulerBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Project 25"),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(
                icon: Icon(Icons.radio),
                text: "Radio",
              ),
              Tab(
                icon: Icon(Icons.satellite_alt),
                text: "Config",
              ),
              Tab(
                icon: Icon(Icons.my_library_books),
                text: "Log",
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            P25Radio(
              currentDirectory: config.parent,
            ),
            Container(),
            SingleChildScrollView(
              reverse: true,
              child: Text(
                style: const TextStyle(
                  fontFamily: "Courier New",
                  fontSize: 8,
                ),
                _worker?.messageQueue.items
                        .map(
                          (s) => s.replaceAll(
                            timestampRegex,
                            '',
                          ),
                        )
                        .join("\n") ??
                    "",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
