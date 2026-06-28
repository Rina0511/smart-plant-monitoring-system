import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sensor Data Report"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: "Export CSV",
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Export function coming soon! (Demo)")),
              );
            },
          )
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('data_plant')
            .orderBy('timestamp', descending: true)
            .limit(50) 
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No data recorded."));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, 
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(Colors.green.shade50),
                columns: const [
                  DataColumn(label: Text('Time', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Land (%)', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Temperature (°C)', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Humidity (%)', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final timestamp = (data['timestamp'] as Timestamp).toDate();
                  
                  // Logic convert Soil Moisture
                  double rawSoil = (data['soil_moisture'] ?? 0).toDouble();
                  double soilPercent = 100 - ((rawSoil / 1024) * 100);
                  
                  double temp = (data['temperature'] ?? 0).toDouble();
                  double humid = (data['humidity'] ?? 0).toDouble();

                  return DataRow(cells: [
                    DataCell(Text(DateFormat('dd/MM HH:mm').format(timestamp))),
                    DataCell(
                      Row(
                        children: [
                          Icon(
                            soilPercent < 30 ? Icons.warning_amber_rounded : Icons.check_circle, 
                            size: 16, 
                            color: soilPercent < 30 ? Colors.orange : Colors.green
                          ),
                          const SizedBox(width: 5),
                          Text(soilPercent.toStringAsFixed(1)),
                        ],
                      )
                    ),
                    DataCell(Text(temp.toStringAsFixed(1))),
                    DataCell(Text(humid.toStringAsFixed(1))),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}