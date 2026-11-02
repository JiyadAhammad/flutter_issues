import 'dart:developer';

import 'package:flutter/material.dart';

void main() {
  runApp(const ReproApp());
}

class ReproApp extends StatelessWidget {
  const ReproApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Issue #195744 Repro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ReproHomePage(),
    );
  }
}

class ReproHomePage extends StatefulWidget {
  const ReproHomePage({super.key});

  @override
  State<ReproHomePage> createState() => _ReproHomePageState();
}

class _ReproHomePageState extends State<ReproHomePage> {
  String? _lastCapturedAssertion;

  @override
  void initState() {
    super.initState();
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exceptionAsString().contains('_hold == null')) {
        setState(() {
          _lastCapturedAssertion = details.exceptionAsString();
        });
      }
      originalOnError?.call(details);
    };
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 2 / 3,
          minChildSize: 1 / 3,
          maxChildSize: 0.9,
          snap: true,
          snapSizes: const <double>[2 / 3],
          builder: (BuildContext context, ScrollController scrollController) {
            return Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.amber.shade100,
                    child: const Row(
                      children: <Widget>[
                        Icon(Icons.touch_app, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Repro Steps:\n'
                            '1. Drag sheet slightly up or down and release (starts snapping).\n'
                            '2. Quickly tap on the list while it is snapping.\n'
                            '3. An assertion "_hold == null" will be triggered.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: 40,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          onTap: () {
                            log('user tapped item $index');
                          },
                          title: Text('Line $index'),
                          subtitle: const Text(
                            'Tap here during snap to reproduce',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue #195744 Reproduction'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Issue #195744',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'DraggableScrollableSheet with snap: \'_hold == null\' assertion when a touch lifts during the snap.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Root Cause:\n'
                      'When a touch interrupts a snapping DraggableScrollableSheet, a HoldScrollActivity starts. '
                      'When the touch lifts without dragging, ScrollableState._handleDragCancel calls _hold.cancel() -> position.goBallistic(0). '
                      'Because _shouldSnap() is true, _DraggableScrollableSheetPosition skips super.goBallistic and starts its own snap controller '
                      'without disposing the old hold activity. As a result, _disposeHold never runs before the assert(_hold == null), causing a crash in debug mode.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_lastCapturedAssertion != null) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(Icons.error, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Assertion Caught!',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _lastCapturedAssertion!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ElevatedButton.icon(
              onPressed: () => _openSheet(context),
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Open DraggableScrollableSheet Modal'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'To verify automatically, run:\nflutter test',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'monospace', color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
