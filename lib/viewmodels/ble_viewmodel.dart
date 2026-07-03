import 'package:flutter/material.dart';

class BleViewModel extends ChangeNotifier {
  bool isConnected = false;
  bool demoMode = false;

  void toggleDemoMode(bool value) {
    demoMode = value;
    notifyListeners();
  }

  Future<void> connectToDevice() async {
    if (demoMode) return;

    // FUTURE BLE LOGIC
    await Future.delayed(const Duration(seconds: 2));
    isConnected = true;
    notifyListeners();
  }
}
