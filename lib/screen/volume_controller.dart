import 'dart:async';
import 'package:flutter/services.dart';

class VolumeController {
  static final VolumeController _instance = VolumeController._internal();
  factory VolumeController() => _instance;
  VolumeController._internal();

  static const volumeChannel = MethodChannel('com.yourapp.volume');

  Timer? _volumeCheckTimer;
  bool _isActive = false;
  double _targetVolume = 0.7;
  double _originalVolume = 1.0;
  Function(String)? _onVolumeViolation;

  // Start monitoring with callback for UI updates
  Future<void> startMonitoring({
    double targetVolume = 0.7,
    Function(String)? onVolumeViolation,
  }) async {
    if (_isActive) return;

    _targetVolume = targetVolume;
    _onVolumeViolation = onVolumeViolation;
    _isActive = true;

    // Store original volume
    try {
      final current = await volumeChannel.invokeMethod('getCurrentVolume');
      _originalVolume = (current as double?) ?? 1.0;
    } catch (e) {
      _originalVolume = 1.0;
    }

    // Set to target volume
    await _setVolume(_targetVolume);

    // Start monitoring
    _volumeCheckTimer?.cancel();
    _volumeCheckTimer = Timer.periodic(Duration(milliseconds: 300), (_) async {
      if (!_isActive) return;

      try {
        final current = await volumeChannel.invokeMethod('getCurrentVolume');
        final volume = (current as double?) ?? _targetVolume;

        // Check BOTH upper AND lower bounds
        if ((volume > _targetVolume + 0.01) || (volume < _targetVolume - 0.01)) {
          // Volume changed - reset it
          await _setVolume(_targetVolume);

          // Notify UI if callback provided
          if (_onVolumeViolation != null) {
            if (volume > _targetVolume) {
              _onVolumeViolation!('Volume limited to ${(_targetVolume * 100).toInt()}%');
            } else {
              _onVolumeViolation!('Volume must remain at ${(_targetVolume * 100).toInt()}%');
            }
          }
        }
      } catch (e) {
        // Silent fail
      }
    });
  }

  Future<void> _setVolume(double volume) async {
    try {
      await volumeChannel.invokeMethod('setVolume', {'volume': volume});
    } catch (e) {
      // Fallback - silent fail
    }
  }

  Future<void> stopMonitoring() async {
    _isActive = false;
    _volumeCheckTimer?.cancel();
    _volumeCheckTimer = null;

    // Restore original volume
    if (_originalVolume > 0 && _originalVolume <= 1.0) {
      await _setVolume(_originalVolume);
    }
  }

  bool get isActive => _isActive;
  double get targetVolume => _targetVolume;
}