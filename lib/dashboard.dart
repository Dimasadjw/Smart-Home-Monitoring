import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_service.dart';
import 'sensor_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key}); // Tambahkan key constructor

  @override
  Widget build(BuildContext context) {
    return Consumer<FirebaseService>(
      builder: (context, firebaseService, child) {
        final data = firebaseService.latestData;
        final doorStatus = firebaseService.doorStatus; // "open" / "closed"

        if (data == null) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 15),
                  Text("Menghubungkan ke Smart Home...",
                      style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text("Smart Home Sensor Dashboard"),
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
          ),

          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // -------------------------
              // SENSOR GAS MQ-2
              // -------------------------
              _buildSensorCard(
                icon: Icons.local_fire_department,
                title: "Sensor Asap/Gas (MQ-2)",
                value: "${data.mq2Ppm.toStringAsFixed(1)} PPM",
                status: data.mq2StatusText,
                color: data.mq2StatusColor,
              ),
              const SizedBox(height: 16),

              // -------------------------
              // SENSOR KETINGGIAN AIR
              // -------------------------
              _buildSensorCard(
                icon: Icons.water_drop,
                title: "Sensor Banjir (Water Level)",
                value: data.waterStatusText, // Menggunakan getter dari Model
                status: data.waterLevelPercent > 80
                    ? "Banjir"
                    : "Aman",
                color: Colors.blue.shade400,
              ),
              const SizedBox(height: 16),

              // -------------------------
              // SENSOR HUJAN
              // -------------------------
              _buildSensorCard(
                icon: data.isRaining
                    ? Icons.cloudy_snowing
                    : Icons.wb_sunny,
                title: "Sensor Hujan (Raindrop)",
                value: data.rainStatusText,
                status: data.isRaining
                    ? "Segera Tutup Jendela"
                    : "Cerah & Aman",
                color: data.isRaining
                    ? Colors.grey.shade600
                    : Colors.orange.shade400,
              ),
              const SizedBox(height: 16),

              // -------------------------
              // KONTROL PINTU UTAMA
              // -------------------------
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          Icon(Icons.door_front_door,
                              size: 40,
                              color: doorStatus == "open"
                                  ? Colors.green
                                  : Colors.red),
                          const SizedBox(width: 15),
                          const Text("Kontrol Pintu Utama",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        doorStatus == "open"
                            ? "Pintu Terbuka"
                            : "Pintu Tertutup",
                        style: TextStyle(
                          fontSize: 18,
                          color: doorStatus == "open"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // BUTTON Aksi Buka/Tutup
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: doorStatus == "open"
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(double.infinity, 50), // Buat tombol full width
                        ),

                        onPressed: () {
                          if (doorStatus == "open") {
                            firebaseService.closeDoor();
                          } else {
                            firebaseService.openDoor();
                          }
                        },

                        child: Text(
                          doorStatus == "open"
                              ? "TUTUP PINTU"
                              : "BUKA PINTU",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  "Data diperbarui: ${data.timestamp.toLocal().toString().split('.')[0]}",
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // CARD TEMPLATE (Dibuat STATIC agar lebih bersih)
  static Widget _buildSensorCard({
    required IconData icon,
    required String title,
    required String value,
    required String status,
    required Color color,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 3),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                          TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(status,
                      style: const TextStyle(
                          fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}