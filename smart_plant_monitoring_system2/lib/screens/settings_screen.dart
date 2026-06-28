import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../main.dart'; 

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  
  Future<void> _generateDemoData(BuildContext context) async {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final Random random = Random();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(child: CircularProgressIndicator()),
    );

    try {
      for (int i = 0; i < 20; i++) {
        DateTime time = DateTime.now().subtract(Duration(minutes: i * 30));
        
        double temp = 25 + random.nextDouble() * 10;
        
        double humid = 50 + random.nextDouble() * 40;
        
        int soil = 300 + random.nextInt(500); 

        await db.collection('data_plant').add({
          'temperature': temp,
          'humidity': humid,
          'soil_moisture': soil,
          'timestamp': Timestamp.fromDate(time),
        });
      }

      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Success! 20 Demo Data points added."), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      print("Error: $e");
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    var collection = db.collection('data_plant');
    var snapshots = await collection.get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All sensor data cleared."), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = themeNotifier.value == ThemeMode.dark;
    
    Color cardColor = Theme.of(context).cardColor;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("Developer Tools", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 10),
          
          // GENERATE DATA CARD
          Card(
            color: Colors.blue.withOpacity(0.1),
            child: ListTile(
              leading: const Icon(Icons.show_chart, color: Colors.blue),
              title: Text("Generate Demo Data", style: TextStyle(color: textColor)),
              subtitle: const Text("Add fake data to test charts"),
              onTap: () => _generateDemoData(context),
            ),
          ),
          
          const SizedBox(height: 10),

          // CLEAR DATA CARD
          Card(
            color: Colors.red.withOpacity(0.1),
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text("Reset Sensor Data", style: TextStyle(color: textColor)),
              subtitle: const Text("Delete all history logs"),
              onTap: () => _clearAllData(context),
            ),
          ),

          const Divider(height: 40),
          const Text("App Settings", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          
          // --- DARK MODE SWITCH ---
          SwitchListTile(
            title: const Text("Dark Mode"),
            subtitle: const Text("Switch app theme"),
            value: isDarkMode,
            activeColor: Colors.green,
            secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onChanged: (val) {
              setState(() {
                themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
              });
            },
          ),
          
          SwitchListTile(
            title: const Text("Notifications"),
            subtitle: const Text("Receive alerts when plant needs water"),
            value: true,
            activeColor: Colors.green,
            onChanged: (val) {},
          ),
        ],
      ),
    );
  }
}