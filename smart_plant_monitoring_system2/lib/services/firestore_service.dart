import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/sensor_reading.dart';    
import '../model/chart_data_point.dart';  

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==========================================
  // 1. SENSOR DATA
  // ==========================================
  Future<SensorReading> fetchCurrentReading() async {
    try {
      final snapshot = await _db.collection('data_plant').orderBy('timestamp', descending: true).limit(1).get();
      
      if (snapshot.docs.isEmpty) return SensorReading.empty();
      
      final data = snapshot.docs.first.data();
      

      double rawSoil = (data['soil_moisture'] ?? 0).toDouble();
      double soilPercent = 100 - ((rawSoil / 1024) * 100);

      return SensorReading(
        soilMoisture: soilPercent.clamp(0.0, 100.0), 
        temperature: (data['temperature'] ?? 0).toDouble(),
        humidity: (data['humidity'] ?? 0).toDouble(),
        timestamp: (data['timestamp'] as Timestamp).toDate(),
      );
    } catch (e) {
      print("Error fetching reading: $e");
      return SensorReading.empty();
    }
  }

  Future<List<ChartDataPoint>> _fetchHistory(String fieldName, {bool isSoil = false}) async {
    final since = DateTime.now().subtract(const Duration(hours: 24));
    try {
      final snapshot = await _db.collection('data_plant')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(since))
          .orderBy('timestamp').get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        double yValue = (data[fieldName] ?? 0).toDouble();

        if (isSoil) yValue = (100 - ((yValue / 1024) * 100)).clamp(0.0, 100.0);
        
        return ChartDataPoint(
          x: (data['timestamp'] as Timestamp).toDate().millisecondsSinceEpoch.toDouble(),
          y: yValue,
        );
      }).toList();
    } catch (e) { 
      return []; 
    }
  }
  
  Future<List<ChartDataPoint>> fetchHistoricalMoisture() => _fetchHistory('soil_moisture', isSoil: true);
  Future<List<ChartDataPoint>> fetchHistoricalTemp() => _fetchHistory('temperature');
  Future<List<ChartDataPoint>> fetchHistoricalHumidity() => _fetchHistory('humidity');

  // ==========================================
  // 2. PUMP CONTROL
  // ==========================================
  Stream<DocumentSnapshot> getPumpStatusStream() => _db.collection('device_control').doc('pump_state').snapshots();
  
  Future<void> togglePump(bool turnOn) async {
    await _db.collection('device_control').doc('pump_state').set({'target_status': turnOn ? "ON" : "OFF"}, SetOptions(merge: true));
  }
  
  Future<void> toggleAutoMode(bool isAuto) async {
    await _db.collection('device_control').doc('pump_state').set({'auto_mode': isAuto, if (isAuto) 'target_status': "OFF"}, SetOptions(merge: true));
  }

  // ==========================================
  // 3. SETTINGS
  // ==========================================
  Stream<DocumentSnapshot> getSettingsStream() => _db.collection('device_control').doc('settings').snapshots();

  Future<void> updateThreshold(double newThreshold) async {
    await _db.collection('device_control').doc('settings').set({'dry_threshold': newThreshold}, SetOptions(merge: true));
  }


  Stream<DocumentSnapshot> getUserProfileStream(String uid) {
    return _db.collection('user_profiles').doc(uid).snapshots();
  }

  Future<void> updateUserProfile(String uid, String fullName, String phone) async {
    await _db.collection('user_profiles').doc(uid).set({
      'fullName': fullName,
      'phone': phone,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }


  Stream<DocumentSnapshot> getUserPlantProfile(String uid) {
    return _db.collection('user_plants').doc(uid).snapshots();
  }


  Future<void> createOrUpdatePlantProfile(String uid, String name, String dateString, String type) async {
    await _db.collection('user_plants').doc(uid).set({
      'plantName': name,
      'plantingDate': dateString,
      'plantType': type, 
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }


  Future<void> deletePlantProfile(String uid) async {
    await _db.collection('user_plants').doc(uid).delete();
  }


  Future<void> createInitialUserData(String uid, String email, String fullName, String phone) async {
    try {

      await _db.collection('user_profiles').doc(uid).set({
        'fullName': fullName.isNotEmpty ? fullName : email.split('@')[0], 
        'email': email,
        'phone': phone.isNotEmpty ? phone : '-', 
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'role': 'user',
      });

      await createOrUpdatePlantProfile(
        uid, 
        "My First Plant", 
        DateTime.now().toIso8601String().split('T')[0], 
        "General"
      );
      
    } catch (e) {
      print("Error creating initial data: $e");
    }
  }
}