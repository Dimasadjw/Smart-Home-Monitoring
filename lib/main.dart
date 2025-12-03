import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_service.dart'; 
import 'dashboard.dart';
import 'firebase_options.dart';

// =====================================================
// MODEL SENSOR DIGABUNG DI FILE INI SESUAI PERMINTAAN
// =====================================================

class SensorData {
  final double mq2Ppm;
  final int waterLevelPercent;
  final bool isRaining;
  final DateTime timestamp;

  SensorData({
    required this.mq2Ppm,
    required this.waterLevelPercent,
    required this.isRaining,
    required this.timestamp,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      mq2Ppm: map['mq2_ppm'] is int
          ? (map['mq2_ppm'] as int).toDouble()
          : (map['mq2_ppm'] ?? 0.0).toDouble(),

      waterLevelPercent: (map['water_level_percent'] ?? 0).toInt(),
      isRaining: map['is_raining'] ?? false,

      timestamp: DateTime.tryParse(map['timestamp'] ?? "") ?? DateTime.now(),
    );
  }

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

  String get rainStatusText =>
      isRaining ? "Hujan Terdeteksi" : "Kondisi Kering";
}

// =====================================================
// MAIN APP
// =====================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirebaseService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DashboardScreen(),
    );
  }
}
