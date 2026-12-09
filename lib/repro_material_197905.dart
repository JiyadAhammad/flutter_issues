import 'package:flutter/material.dart';

class ReproMaterial197905 extends StatelessWidget {
  const ReproMaterial197905({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.label,
            indicatorAnimation: TabIndicatorAnimation.linear,
            indicator: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.15),
              border: Border.all(color: Colors.indigo),
              borderRadius: radius,
            ),
            splashBorderRadius: radius,
            splashFactory: InkRipple.splashFactory,
            tabs: const [Tab(text: 'Mon'), Tab(text: 'Tue'), Tab(text: 'Wed')],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Monday')),
            Center(child: Text('Tuesday')),
            Center(child: Text('Wednesday')),
          ],
        ),
      ),
    );
  }
}