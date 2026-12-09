import 'package:flutter/material.dart';

class Repro197984Page extends StatefulWidget {
  const Repro197984Page({super.key});

  @override
  State<Repro197984Page> createState() => _Repro197984PageState();
}

class _Repro197984PageState extends State<Repro197984Page> {
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Simulates the matrix InteractiveViewer produces when a two-finger pinch
  // collapses both fingers to the same point (details.scale == 0):
  // the matrix scale becomes 0 and subsequent scale/translate arithmetic
  // divides by it, poisoning the matrix with NaN/Infinity.
  void _poisonMatrix(double badValue) {
    _controller.value = Matrix4.identity()..setEntry(0, 0, badValue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Issue #197984: InteractiveViewer closestOverall crash',
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                ElevatedButton(
                  onPressed: () => _poisonMatrix(double.nan),
                  child: const Text('Poison matrix with NaN'),
                ),
                ElevatedButton(
                  onPressed: () => _poisonMatrix(double.infinity),
                  child: const Text('Poison matrix with Infinity'),
                ),
                ElevatedButton(
                  onPressed: () => _controller.value = Matrix4.identity(),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Expanded(
            child: InteractiveViewer(
              transformationController: _controller,
              child: Container(
                color: Colors.amber,
                alignment: Alignment.center,
                child: const Text('Pan me'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
