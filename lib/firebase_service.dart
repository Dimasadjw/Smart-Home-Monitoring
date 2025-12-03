// lib/firebase_service.dart

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'sensor_model.dart'; // Import Model yang sudah kita pisahkan

class FirebaseService extends ChangeNotifier {
  final _db = FirebaseDatabase.instance.ref();

  // PATH SENSOR: Mengacu ke node /sensor
  final String _sensorPath = "sensor"; 
  // PATH PINTU: Mengacu ke node /pintu/status
  final String _doorStatusPath = "pintu/status"; 

  SensorData? latestData;
  String doorStatus = "closed"; // default jika belum terbaca

  FirebaseService() {
    _listenToSensorData();
    _listenToDoorStatus();
  }

  // ------------------------------
  // LISTENER DATA SENSOR (PATH: /sensor)
  // ------------------------------
  void _listenToSensorData() {
    _db.child(_sensorPath).onValue.listen((event) {
      final snapshot = event.snapshot;
      
      // Cek apakah data ada dan merupakan Map
      if (snapshot.value == null || snapshot.value is! Map) {
        latestData = null; // Set null jika tidak ada data
        notifyListeners();
        return;
      }

      final raw = snapshot.value as Map<dynamic, dynamic>;
      
      try {
          latestData = SensorData.fromMap(raw);
          debugPrint('Data Sensor Berhasil Di-parse: ${latestData!.mq2Ppm}');
      } catch (e) {
          debugPrint('ERROR PARSING SENSOR DATA: $e');
          latestData = null;
      }
      
      notifyListeners();
    });
  }

  // ------------------------------
  // LISTENER STATUS PINTU (PATH: /pintu/status)
  // ------------------------------
  void _listenToDoorStatus() {
    _db.child(_doorStatusPath).onValue.listen((event) {
      if (!event.snapshot.exists) return;

      // Ambil nilai dan pastikan dikonversi ke String
      doorStatus = event.snapshot.value.toString().toLowerCase(); 
      notifyListeners();
    });
  }

  // ------------------------------
  // FUNGSI BUKA & TUTUP PINTU
  // ------------------------------
  Future<void> openDoor() async {
    // Menulis ke /pintu/status
    await _db.child(_doorStatusPath).set("open");
  }

  Future<void> closeDoor() async {
    // Menulis ke /pintu/status
    await _db.child(_doorStatusPath).set("closed");
  }
}