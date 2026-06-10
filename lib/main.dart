import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Average Speed',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SpeedTrackerPage(),
    );
  }
}

class SpeedTrackerPage extends StatefulWidget {
  const SpeedTrackerPage({super.key});

  @override
  State<SpeedTrackerPage> createState() => _SpeedTrackerPageState();
}

class _SpeedTrackerPageState extends State<SpeedTrackerPage> {
  static const int _sessionDuration = 30; // seconds

  bool _isTracking = false;
  bool _isDone = false;
  int _secondsLeft = _sessionDuration;
  double _averageSpeed = 0.0;
  double _currentSpeed = 0.0;
  String _statusMessage = 'Press Start to begin tracking';

  final List<double> _speedReadings = [];
  StreamSubscription<Position>? _positionStream;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _positionStream?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<bool> _handlePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _statusMessage = 'Location services are disabled.');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _statusMessage = 'Location permission denied.');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _statusMessage = 'Location permission permanently denied.');
      return false;
    }

    return true;
  }

  Future<void> _startTracking() async {
    final hasPermission = await _handlePermission();
    if (!hasPermission) return;

    setState(() {
      _isTracking = true;
      _isDone = false;
      _secondsLeft = _sessionDuration;
      _speedReadings.clear();
      _averageSpeed = 0.0;
      _currentSpeed = 0.0;
      _statusMessage = 'Tracking...';
    });

    // Start GPS stream
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      final speedMs = position.speed < 0 ? 0.0 : position.speed;
      final speedKmh = speedMs * 3.6;
      setState(() {
        _currentSpeed = speedKmh;
        _speedReadings.add(speedKmh);
      });
    });

    // Start 30-second countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsLeft--;
      });

      if (_secondsLeft <= 0) {
        _stopTracking();
      }
    });
  }

  void _stopTracking() {
    _positionStream?.cancel();
    _countdownTimer?.cancel();

    double avg = 0.0;
    if (_speedReadings.isNotEmpty) {
      avg = _speedReadings.reduce((a, b) => a + b) / _speedReadings.length;
    }

    setState(() {
      _isTracking = false;
      _isDone = true;
      _averageSpeed = avg;
      _statusMessage = 'Session complete!';
    });
  }

  void _reset() {
    setState(() {
      _isTracking = false;
      _isDone = false;
      _secondsLeft = _sessionDuration;
      _averageSpeed = 0.0;
      _currentSpeed = 0.0;
      _speedReadings.clear();
      _statusMessage = 'Press Start to begin tracking';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E21),
        title: const Text(
          'Average Speed Tracker',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Status message
              Text(
                _statusMessage,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),

              // Countdown circle
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CircularProgressIndicator(
                      value: _isTracking
                          ? _secondsLeft / _sessionDuration
                          : _isDone
                              ? 0
                              : 1,
                      strokeWidth: 10,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isTracking ? Colors.blueAccent : Colors.white24,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isTracking ? '$_secondsLeft' : (_isDone ? '0' : '30'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'seconds',
                        style: TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),

              // Speed cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SpeedCard(
                    label: 'Current Speed',
                    value: _currentSpeed.toStringAsFixed(1),
                    unit: 'km/h',
                    color: Colors.blueAccent,
                  ),
                  _SpeedCard(
                    label: 'Average Speed',
                    value: _isDone || _speedReadings.isNotEmpty
                        ? (_speedReadings.isNotEmpty
                            ? (_speedReadings.reduce((a, b) => a + b) /
                                    _speedReadings.length)
                                .toStringAsFixed(1)
                            : '0.0')
                        : '---',
                    unit: _isDone || _speedReadings.isNotEmpty ? 'km/h' : '',
                    color: Colors.greenAccent,
                  ),
                ],
              ),

              // Readings count
              if (_isTracking)
                Text(
                  '${_speedReadings.length} GPS readings collected',
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),

              // Final result
              if (_isDone)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '🏁 Final Average Speed',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_averageSpeed.toStringAsFixed(2)} km/h',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '(${(_averageSpeed / 3.6).toStringAsFixed(2)} m/s)',
                        style: const TextStyle(color: Colors.white38, fontSize: 13),
                      ),
                    ],
                  ),
                ),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!_isTracking)
                    ElevatedButton.icon(
                      onPressed: _isDone ? _reset : _startTracking,
                      icon: Icon(_isDone ? Icons.refresh : Icons.play_arrow),
                      label: Text(_isDone ? 'Reset' : 'Start'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isDone ? Colors.orange : Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 14),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  if (_isTracking)
                    ElevatedButton.icon(
                      onPressed: _stopTracking,
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop Early'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 14),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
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

class _SpeedCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _SpeedCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 26, fontWeight: FontWeight.bold)),
          Text(unit, style: TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
        ],
      ),
    );
  }
}