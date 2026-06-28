import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class PlantProfileScreen extends StatefulWidget {
  const PlantProfileScreen({super.key});

  @override
  State<PlantProfileScreen> createState() => _PlantProfileScreenState();
}

class _PlantProfileScreenState extends State<PlantProfileScreen> {
  final FirestoreService _service = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  void _showPlantDialog({String? currentName, String? currentType, String? currentDate}) {
    final nameCtrl = TextEditingController(text: currentName ?? "");
    final typeCtrl = TextEditingController(text: currentType ?? "");
    final dateCtrl = TextEditingController(text: currentDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(currentName == null ? "Add New Tree" : "Edit Tree Information"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Plant Name (e.g.: Chili)"),
            ),
            const SizedBox(height: 10),
            
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(labelText: "Type (e.g. Vegetables/Flowers)"),
            ),
            const SizedBox(height: 10),
            
            TextField(
              controller: dateCtrl,
              readOnly: true, 
              decoration: const InputDecoration(
                labelText: "Planting Date",
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty && user != null) {
                await _service.createOrUpdatePlantProfile(
                  user!.uid, 
                  nameCtrl.text.trim(), 
                  dateCtrl.text,
                  typeCtrl.text.trim() 
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data is saved!"), backgroundColor: Colors.green));
                }
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete the Tree?"),
        content: const Text("Are you sure? The sensor history data will not be lost, but the tree profile will be deleted.."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              if (user != null) {
                await _service.deletePlantProfile(user!.uid);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("The tree was successfully extinguished."), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text("delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  int calculateDays(String dateStr) {
    try {
      DateTime plantingDate = DateTime.parse(dateStr);
      return DateTime.now().difference(plantingDate).inDays;
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Scaffold(body: Center(child: Text("Please Login")));

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Plant Profile"),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: StreamBuilder<DocumentSnapshot>(
        stream: _service.getUserPlantProfile(user!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.nature_people, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  const Text("No plant profile found.", style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _showPlantDialog(), // Buka dialog tambah
                    icon: const Icon(Icons.add),
                    label: const Text("Add Plant Now"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          String plantName = data['plantName'] ?? "My Plant";
          String plantingDate = data['plantingDate'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
          String plantType = data['plantType'] ?? "General"; // Ambil jenis pokok

          int daysOld = calculateDays(plantingDate);
          int weeksOld = (daysOld / 7).floor();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                            child: Icon(Icons.local_florist, size: 40, color: Colors.green.shade700),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Plant Profile", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(plantName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                                Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                                  child: Text(plantType, style: TextStyle(color: Colors.blue.shade800, fontSize: 12, fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30),
                      _buildDetailRow("Planting Date", plantingDate),
                      _buildDetailRow("Plant Age", "$daysOld days"),
                      _buildDetailRow("Status", "Active ✅"),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: _buildStatCard(Icons.favorite, "Health", "Good", Colors.green)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildStatCard(Icons.calendar_month, "Duration", "$weeksOld Weeks", Colors.orange)),
                  ],
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showPlantDialog(currentName: plantName, currentDate: plantingDate, currentType: plantType),
                        icon: const Icon(Icons.edit),
                        label: const Text("Edit Info"),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), foregroundColor: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _confirmDelete,
                        icon: const Icon(Icons.delete),
                        label: const Text("Delete"),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}