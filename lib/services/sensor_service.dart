import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light/light.dart';

final sensorServiceProvider = Provider<SensorService>((ref) {
  return SensorService();
});

class SensorService {
  Light? _light;
  StreamSubscription<int>? _lightSubscription;
  StreamSubscription<AccelerometerEvent>? _accelSubscription;

  bool isDark = false;
  bool isFaceDown = false;

  int _currentLux = 0;
  double _z = 0;
  double _x = 0;
  double _y = 0;

  // Combine conditions
  bool get isReadyToStudy => isDark && isFaceDown;

  void startListening(void Function(bool isReady) onStateChanged) {
    _light = Light();

    try {
      _lightSubscription = _light?.lightSensorStream.listen((int luxValue) {
        _currentLux = luxValue;
        isDark = luxValue < 15; // Dark threshold
        onStateChanged(isReadyToStudy);
      });
    } catch (exception) {
      // Ignore
    }

    _accelSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      _x = event.x;
      _y = event.y;
      _z = event.z;

      // When face down, Z is generally near -9.8, and X, Y are near 0.
      // Allowing some wiggle room
      isFaceDown = _z < -7.0 && _x.abs() < 4.0 && _y.abs() < 4.0;
      onStateChanged(isReadyToStudy);
    });
  }

  void stopListening() {
    _lightSubscription?.cancel();
    _accelSubscription?.cancel();
  }

  // Diagnostics
  Map<String, dynamic> getCurrentReadings() {
    return {
      'lux': _currentLux,
      'x': _x,
      'y': _y,
      'z': _z,
      'isFaceDown': isFaceDown,
      'isDark': isDark,
    };
  }
}
