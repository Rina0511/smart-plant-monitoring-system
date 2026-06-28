import 'package:cloud_firestore/cloud_firestore.dart';

class SensorReading {
  final double temperature;
  final double humidity;
  final double soilMoisture;
  final DateTime timestamp;

  SensorReading({
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.timestamp,
  });

  // Factory to convert Firestore JSON to Dart Object
  factory SensorReading.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return SensorReading(
      temperature: (data['temperature'] ?? 0).toDouble(),
      humidity: (data['humidity'] ?? 0).toDouble(),
      // Ensure we map 'soil_moisture' from DB to 'soilMoisture' in App
      soilMoisture: (data['soil_moisture'] ?? 0).toDouble(),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  // Factory for empty state (prevents crashes)
  factory SensorReading.empty() {
    return SensorReading(
      temperature: 0.0,
      humidity: 0.0,
      soilMoisture: 0.0,
      timestamp: DateTime.now(),
    );
  }
}