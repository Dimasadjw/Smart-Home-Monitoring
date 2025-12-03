import 'package:flutter/material.dart';

class SensorData {
  // Properti Model Dart
  final double mq2Ppm; // Nilai PPM dari 'mq2'
  final int waterLevelPercent; // Nilai Persentase dari 'water' (100 atau 0)
  final bool isRaining; // Status Hujan dari 'raindrop'
  final DateTime timestamp; // Placeholder untuk Timestamp

  SensorData({
    required this.mq2Ppm,
    required this.waterLevelPercent,
    required this.isRaining,
    required this.timestamp,
  });

  // -------------------------------
  // Factory: Konversi Map Firebase → Objek SensorData
  // -------------------------------
  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    // Helper untuk mengkonversi ke double secara aman
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return 0.0;
    }

    // Water Sensor: 1=High (100%), 0=Low (0%)
    int _toWaterPercent(dynamic value) {
      if (value is int && value == 1) return 100;
      return 0;
    }
    
    // Raindrop: 1 = Hujan, 0 = Kering
    bool _isRaining(dynamic value) {
      if (value == null) return false;
      if (value is int) return value == 1; 
      return false;
    }

    return SensorData(
      mq2Ppm: _toDouble(map['mq2']), 
      waterLevelPercent: _toWaterPercent(map['water']),
      isRaining: _isRaining(map['raindrop']), 
      timestamp: DateTime.now(),
    );
  }

  // -------------------------------
  // Getter Logika UI
  // -------------------------------
  
  // MQ2 Status
  Color get mq2StatusColor {
    if (mq2Ppm > 700) return Colors.red.shade700;
    if (mq2Ppm > 300) return Colors.amber.shade700;
    return Colors.green.shade600;
  }

  String get mq2StatusText {
    if (mq2Ppm > 700) return "BAHAYA!";
    if (mq2Ppm > 300) return "WASPADA!";
    return "Kondisi Aman";
  }

  // Hujan Status
  String get rainStatusText =>
      isRaining ? "Hujan Terdeteksi" : "Kondisi Kering";

  // Water Status (Koreksi untuk warna Merah saat penuh)
  String get waterStatusText {
    if (waterLevelPercent >= 100) return "LEVEL AIR TINGGI"; 
    return "Level Air Rendah";
  }

  Color get waterStatusColor {
    if (waterLevelPercent >= 100) return Colors.red.shade700; 
    return Colors.blue.shade400;
  }
} 