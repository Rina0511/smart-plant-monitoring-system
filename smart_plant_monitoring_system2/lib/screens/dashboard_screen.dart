import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart'; 
import 'settings_screen.dart';      
import 'profile_screen.dart';       
import 'plant_guide_screen.dart';   
import 'report_screen.dart';        
import 'plant_profile_screen.dart'; 

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final String userEmail = user?.email ?? "User";
    final String userName = userEmail.split('@')[0];
    
    // --- THEME LOGIC (Dark Mode Support) ---
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color cardColor = Theme.of(context).cardColor;
    final Color subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      // Background color is handled automatically by main.dart theme
      appBar: AppBar(
        title: const Text("Smart Plant Monitoring", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        centerTitle: true,
      ),
      
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade700, Colors.green.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              accountName: Text("Hello, $userName!", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text(userEmail),
              currentAccountPicture: CircleAvatar(
                backgroundColor: cardColor,
                child: Text(userName[0].toUpperCase(), style: TextStyle(fontSize: 30, color: Colors.green.shade700)),
              ),
            ),
            
            _buildDrawerItem(context, Icons.dashboard, 'Dashboard', null),
            _buildDrawerItem(context, Icons.person, 'My Profile', const ProfileScreen()),
            _buildDrawerItem(context, Icons.account_tree, 'My Plant Profile', const PlantProfileScreen()),
            _buildDrawerItem(context, Icons.menu_book, 'Plant Care Guide', const PlantGuideScreen()),
            _buildDrawerItem(context, Icons.table_chart, 'Data Report & Logs', const ReportScreen()),
            
            const Divider(),
            _buildDrawerItem(context, Icons.settings, 'Settings', const SettingsScreen()),
            
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Log Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if(context.mounted) {
                   Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
            ),
          ],
        ),
      ),

      // --- BODY DASHBOARD ---
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('data_plant')
            .orderBy('timestamp', descending: true)
            .limit(20)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // Default values
          double currentTemp = 0;
          double currentSoil = 0;
          double currentHumid = 0;
          DateTime? lastUpdated;

          if (docs.isNotEmpty) {
            final latest = docs.first.data() as Map<String, dynamic>;
            currentTemp = (latest['temperature'] ?? 0).toDouble();
            currentHumid = (latest['humidity'] ?? 0).toDouble();
            
            double rawSoil = (latest['soil_moisture'] ?? 0).toDouble();
            currentSoil = 100 - ((rawSoil / 1024) * 100);
            
            lastUpdated = (latest['timestamp'] as Timestamp).toDate();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. STATUS CARD
                PlantStatusCard(
                  soilMoisture: currentSoil,
                  lastUpdated: lastUpdated,
                ),

                const SizedBox(height: 20),
                Text("Sensor Readings", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                const SizedBox(height: 10),

                // 2. GRID SENSOR
                Row(
                  children: [
                    Expanded(child: _buildSensorBox("Soil", "${currentSoil.toStringAsFixed(0)}%", Icons.water_drop, Colors.blue, cardColor, textColor, subTextColor)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSensorBox("Temp", "${currentTemp.toStringAsFixed(1)}°C", Icons.thermostat, Colors.orange, cardColor, textColor, subTextColor)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSensorBox("Humidity", "${currentHumid.toStringAsFixed(0)}%", Icons.cloud, Colors.purple, cardColor, textColor, subTextColor)),
                  ],
                ),

                const SizedBox(height: 20),
                
                // 3. PUMP CONTROL
                PumpControlCard(isDark: isDark),

                const SizedBox(height: 25),
                Text("Analytics History", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                const SizedBox(height: 10),

                // Graph 1: Soil Moisture
                SensorChartCard(
                  title: "Soil Moisture (%)",
                  sensorField: "soil_moisture",
                  lineColor: Colors.blue,
                  docs: docs,
                  minY: 0, maxY: 100, unit: "%",
                  isDark: isDark,
                ),
                const SizedBox(height: 15),
                
                // Graph 2: Temperature
                SensorChartCard(
                  title: "Temperature (°C)",
                  sensorField: "temperature",
                  lineColor: Colors.orange,
                  docs: docs,
                  minY: 20, maxY: 45, unit: "°C",
                  isDark: isDark,
                ),
                const SizedBox(height: 15),

                // Graph 3: Humidity
                SensorChartCard(
                  title: "Humidity (%)",
                  sensorField: "humidity",
                  lineColor: Colors.purple,
                  docs: docs,
                  minY: 0, maxY: 100, unit: "%",
                  isDark: isDark,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, Widget? page) {
    return ListTile(
      leading: Icon(icon, color: Colors.green.shade700),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: () {
        Navigator.pop(context); 
        if (page != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => page));
        }
      },
    );
  }

  Widget _buildSensorBox(String label, String value, IconData icon, Color iconColor, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,5))],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
          Text(label, style: TextStyle(fontSize: 12, color: subTextColor)),
        ],
      ),
    );
  }
}

// ==========================================
// WIDGET CLASSES
// ==========================================

class PlantStatusCard extends StatelessWidget {
  final double soilMoisture;
  final DateTime? lastUpdated;

  const PlantStatusCard({super.key, required this.soilMoisture, this.lastUpdated});

  @override
  Widget build(BuildContext context) {
    String message = "Your plant is happy! 🌿";
    Color bgColor = Colors.green.shade600;
    
    if (soilMoisture < 30) {
      message = "Thirsty! Need water. 💧";
      bgColor = Colors.orange.shade700;
    }

    String timeStr = lastUpdated != null 
        ? DateFormat('hh:mm a').format(lastUpdated!) 
        : "--:--";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: bgColor.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Icon(Icons.local_florist, size: 40, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text("Last update: $timeStr", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class PumpControlCard extends StatelessWidget {
  final bool isDark;
  const PumpControlCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final FirestoreService service = FirestoreService();
    Color textColor = isDark ? Colors.white : Colors.black87;
    Color subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    Color bgColor = Theme.of(context).cardColor;

    return StreamBuilder<DocumentSnapshot>(
      stream: service.getPumpStatusStream(),
      builder: (context, snapshot) {
        bool isAuto = false;
        bool isPumpOn = false;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          isAuto = data['auto_mode'] ?? false;
          isPumpOn = (data['target_status'] ?? "OFF") == "ON";
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,5))],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water, color: Colors.blue),
                      const SizedBox(width: 10),
                      Text("Water Pump", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isPumpOn ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isPumpOn ? "ACTIVE" : "IDLE",
                      style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold,
                        color: isPumpOn ? Colors.green : Colors.red,
                      ),
                    ),
                  )
                ],
              ),
              const Divider(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Auto Mode", style: TextStyle(color: subTextColor, fontSize: 12)),
                      Switch(
                        value: isAuto,
                        activeColor: Colors.green,
                        onChanged: (val) => service.toggleAutoMode(val),
                      ),
                    ],
                  ),
                  IgnorePointer(
                    ignoring: isAuto, 
                    child: Opacity(
                      opacity: isAuto ? 0.5 : 1.0,
                      child: ElevatedButton(
                        onPressed: () => service.togglePump(!isPumpOn),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPumpOn ? Colors.red.shade100 : Colors.blue.shade50,
                          foregroundColor: isPumpOn ? Colors.red : Colors.blue,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(isPumpOn ? "STOP PUMP" : "START PUMP"),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================= ENHANCED GRAPH WIDGET =======================
class SensorChartCard extends StatelessWidget {
  final String title;
  final String sensorField;
  final Color lineColor;
  final List<QueryDocumentSnapshot> docs;
  final double minY;
  final double maxY;
  final String unit;
  final bool isDark; 

  const SensorChartCard({
    super.key,
    required this.title,
    required this.sensorField,
    required this.lineColor,
    required this.docs,
    this.minY = 0,
    this.maxY = 100,
    this.unit = "",
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = [];
    
    // Theme Colors
    Color textColor = isDark ? Colors.white70 : Colors.grey[700]!;
    Color gridColor = isDark ? Colors.white10 : Colors.grey.shade200;
    Color bgColor = Theme.of(context).cardColor;

    // Convert data Firebase ke titik graf
    for (var i = docs.length - 1; i >= 0; i--) {
      final data = docs[i].data() as Map<String, dynamic>;
      double val = (data[sensorField] ?? 0).toDouble();
      if(sensorField == 'soil_moisture') val = 100 - ((val / 1024) * 100);
      spots.add(FlSpot((docs.length - 1 - i).toDouble(), val));
    }

    return Container(
      height: 300, 
      padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                // 1. GRID LINES
                gridData: FlGridData(
                  show: true, 
                  drawVerticalLine: true,
                  horizontalInterval: (maxY - minY) / 5,
                  getDrawingHorizontalLine: (value) => FlLine(color: gridColor, strokeWidth: 1),
                  getDrawingVerticalLine: (value) => FlLine(color: gridColor, strokeWidth: 1),
                ),
                // 2. LABELS
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true, // TIME LABELS
                      reservedSize: 30,
                      interval: (docs.length / 5).ceil().toDouble(),
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        int dataIndex = (docs.length - 1) - index;
                        if (dataIndex >= 0 && dataIndex < docs.length) {
                          try {
                            final data = docs[dataIndex].data() as Map<String, dynamic>;
                            final timestamp = (data['timestamp'] as Timestamp).toDate();
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(DateFormat('HH:mm').format(timestamp), style: TextStyle(fontSize: 10, color: textColor)),
                            );
                          } catch (e) { return const Text(""); }
                        }
                        return const Text("");
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true, // VALUE LABELS
                      interval: (maxY - minY) / 5,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toInt().toString(), style: TextStyle(fontSize: 10, color: textColor));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: true, border: Border(bottom: BorderSide(color: gridColor), left: BorderSide(color: gridColor))),
                minY: minY, maxY: maxY,
                minX: 0, maxX: (docs.isEmpty ? 0 : docs.length - 1).toDouble(),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: lineColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false), 
                    belowBarData: BarAreaData(show: true, color: lineColor.withOpacity(0.15)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}