import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

void main() => runApp(const ThrottleMeterApp());

class ThrottleMeterApp extends StatelessWidget {
  const ThrottleMeterApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ThrottleMeter',
      theme: ThemeData.dark().copyWith(
        colorScheme: ThemeData.dark().colorScheme.copyWith(
              primary: Colors.redAccent,
              onPrimary: Colors.white,
            ),
      ),
      home: const SpeedometerScreen(),
    );
  }
}

class SpeedometerScreen extends StatefulWidget {
  const SpeedometerScreen({Key? key}) : super(key: key);

  @override
  _SpeedometerScreenState createState() => _SpeedometerScreenState();
}

class _SpeedometerScreenState extends State<SpeedometerScreen>
    with SingleTickerProviderStateMixin {
  double _currentSpeed = 0;
  late AnimationController _controller;
  late Animation<double> _speedAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _updateAnimation(0);
  }

 void _updateAnimation(double newSpeed) {
  // 1. Use double bounds so clamp() returns a double
  final double target = newSpeed.clamp(0.0, 200.0);

  // 2. Rebuild the Tween with the new target
  _speedAnimation = Tween<double>(
    begin: _currentSpeed,
    end: target,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
  )..addListener(() => setState(() {}));

  // 3. Update your state field
  _currentSpeed = target;

  // 4. Pass a double to forward()
  _controller.forward(from: 0.0);
}


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildGauge() {
    return SizedBox(
      width: 260,
      height: 260,
      child: SfRadialGauge(
        axes: <RadialAxis>[
          RadialAxis(
            minimum: 0,
            maximum: 200,
            showTicks: true,
            showLabels: true,
            axisLineStyle: const AxisLineStyle(thickness: 16),
            ranges: <GaugeRange>[
              GaugeRange(startValue: 0, endValue: 80, color: Colors.green),
              GaugeRange(startValue: 80, endValue: 140, color: Colors.orange),
              GaugeRange(startValue: 140, endValue: 200, color: Colors.red),
            ],
            pointers: <GaugePointer>[
              NeedlePointer(value: _speedAnimation.value),
            ],
            annotations: <GaugeAnnotation>[
              GaugeAnnotation(
                widget: Text(
                  '${_speedAnimation.value.toInt()} km/h',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                angle: 90,
                positionFactor: 0.55,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ThrottleMeter')),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGauge(),
              const SizedBox(height: 32),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ControlButton(
                    icon: Icons.remove,
                    onPressed: () => _updateAnimation(_currentSpeed - 5),
                  ),
                  const SizedBox(width: 24),
                  ControlButton(
                    icon: Icons.add,
                    onPressed: () => _updateAnimation(_currentSpeed + 5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const ControlButton({
    Key? key,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(16),
        primary: colorScheme.primary,
        onPrimary: colorScheme.onPrimary,
        elevation: 4,
      ),
      child: Icon(icon, size: 32),
    );
  }
}
