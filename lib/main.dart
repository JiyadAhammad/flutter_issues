import 'dart:developer';

import 'package:flutte_issue/repro_197984.dart';
import 'package:flutte_issue/repro_material_197905.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ReproApp());
}

class ReproApp extends StatelessWidget {
  const ReproApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Issue #195744 Test App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ReproMaterial197905(),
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
    final void Function(FlutterErrorDetails)? originalOnError =
        FlutterError.onError;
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
        return const _InteractiveSheetContent();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue #195744 Device Tester'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Info card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(Icons.bug_report, color: Colors.deepPurple),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Issue #195744 Verification',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bug: Touching and lifting finger while DraggableScrollableSheet is snapping throws assertion "_hold == null".',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Manual Test Steps on Device:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '1. Tap "Open DraggableScrollableSheet Modal" below.\n'
                      '2. Drag the sheet slightly up or down between snap sizes (e.g. around 50%) and let go.\n'
                      '3. While it is visibly moving/snapping, tap on any line item.\n'
                      '4. Verify: No crash or assertion dialog appears.',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live status banner
            if (_lastCapturedAssertion != null) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(Icons.cancel, color: Colors.red, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'ASSERTION FAILED!',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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
            ] else ...<Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.check_circle, color: Colors.green.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Status: All clear (No assertion thrown)',
                            style: TextStyle(
                              color: Colors.green.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Open sheet button
            ElevatedButton.icon(
              onPressed: () => _openSheet(context),
              icon: const Icon(Icons.touch_app),
              label: const Text('Open DraggableScrollableSheet Modal'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Automated tests instructions card
            Card(
              color: Colors.grey.shade100,
              child: const Padding(
                padding: EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Terminal Commands for Device / CI:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '# Run unit / widget tests:\n'
                      'flutter test\n\n'
                      '# Run automated integration test on physical device:\n'
                      'flutter test integration_test/app_test.dart -d <device_id>',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InteractiveSheetContent extends StatefulWidget {
  const _InteractiveSheetContent();

  @override
  State<_InteractiveSheetContent> createState() =>
      _InteractiveSheetContentState();
}

class _InteractiveSheetContentState extends State<_InteractiveSheetContent> {
  final DraggableScrollableController _controller =
      DraggableScrollableController();
  double _currentSize = 2 / 3;
  String _lastTapMessage = 'Tap any item while sheet is moving to test!';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          _currentSize = _controller.size;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    final double sizePercent = _currentSize * 100;
    final message =
        'Tapped Item $index at ${sizePercent.toStringAsFixed(1)}% size - Handled cleanly!';
    log(message);
    setState(() {
      _lastTapMessage = '✓ $message';
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.green.shade800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _controller,
      expand: false,
      initialChildSize: 2 / 3,
      minChildSize: 1 / 3,
      maxChildSize: 0.9,
      snap: true,
      snapSizes: const <double>[2 / 3],
      builder: (BuildContext context, ScrollController scrollController) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              // Grab handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              // Live extent bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: Colors.grey.shade100,
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.height, size: 18, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'Sheet Size: ${(_currentSize * 100).toStringAsFixed(1)}% (Snap target: 66.7%)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Feedback banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: Colors.amber.shade50,
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.touch_app, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lastTapMessage,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.brown.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // List items
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: 40,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.deepPurple.shade50,
                        child: Text(
                          '$index',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      title: Text('Line $index'),
                      subtitle: const Text(
                        'Tap to test interrupt while sheet snaps',
                      ),
                      onTap: () => _onItemTapped(index),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
