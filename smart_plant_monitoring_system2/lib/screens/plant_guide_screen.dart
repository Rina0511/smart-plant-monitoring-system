import 'package:flutter/material.dart';

class PlantInfo {
  final String nameMs; 
  final String nameEn; 
  final String idealTemp;
  final String idealMoisture;
  final String tipsMs; 
  final String tipsEn; 
  final IconData icon;
  final Color color;

  PlantInfo({
    required this.nameMs,
    required this.nameEn,
    required this.idealTemp,
    required this.idealMoisture,
    required this.tipsMs,
    required this.tipsEn,
    required this.icon,
    required this.color,
  });
}

class PlantGuideScreen extends StatefulWidget {
  const PlantGuideScreen({super.key});

  @override
  State<PlantGuideScreen> createState() => _PlantGuideScreenState();
}

class _PlantGuideScreenState extends State<PlantGuideScreen> {
  bool isMalay = true; 

  final List<PlantInfo> allPlants = [
    PlantInfo(
      nameMs: "Cili Padi",
      nameEn: "Bird's Eye Chili",
      idealTemp: "25°C - 35°C",
      idealMoisture: "40% - 60%",
      tipsMs: "Suka cahaya matahari penuh. Jangan siram banjir. Tuai bila merah menyala.",
      tipsEn: "Loves full sunlight. Do not overwater. Harvest when they turn bright red.",
      icon: Icons.whatshot,
      color: Colors.red,
    ),
    PlantInfo(
      nameMs: "Pandan",
      nameEn: "Screwpine (Pandan)",
      idealTemp: "25°C - 32°C",
      idealMoisture: "60% - 80%",
      tipsMs: "Suka air & tanah lembap. Boleh hidup separa teduh. Cantas daun tua selalu.",
      tipsEn: "Loves water & moist soil. Can survive in partial shade. Prune old leaves regularly.",
      icon: Icons.grass,
      color: Colors.green.shade800,
    ),
    PlantInfo(
      nameMs: "Limau Kasturi",
      nameEn: "Calamansi Lime",
      idealTemp: "28°C - 38°C",
      idealMoisture: "50% - 70%",
      tipsMs: "Perlukan panas terik untuk berbuah. Baja 2 minggu sekali.",
      tipsEn: "Needs intense heat to fruit well. Fertilize once every 2 weeks.",
      icon: Icons.circle,
      color: Colors.orange,
    ),
    PlantInfo(
      nameMs: "Pokok Kari",
      nameEn: "Curry Leaf Plant",
      idealTemp: "26°C - 35°C",
      idealMoisture: "30% - 50%",
      tipsMs: "Tahan lasak. Biar tanah kering sedikit sebelum siram. Cantas pucuk untuk rimbun.",
      tipsEn: "Hardy plant. Let soil dry slightly before watering. Prune tips to encourage bushiness.",
      icon: Icons.eco,
      color: Colors.green,
    ),
    PlantInfo(
      nameMs: "Kunyit",
      nameEn: "Turmeric",
      idealTemp: "20°C - 30°C",
      idealMoisture: "50% - 70%",
      tipsMs: "Tanam pasu besar. Suka tanah gembur. Daun boleh buat masak lemak.",
      tipsEn: "Use a large pot. Loves loose soil. Leaves can be used in cooking.",
      icon: Icons.spa,
      color: Colors.orangeAccent,
    ),
    PlantInfo(
      nameMs: "Bunga Raya",
      nameEn: "Hibiscus",
      idealTemp: "18°C - 30°C",
      idealMoisture: "50% - 70%",
      tipsMs: "Bunga kebangsaan. Perlukan air yang cukup tetapi tanah bersaliran baik.",
      tipsEn: "National flower. Needs sufficient water but well-drained soil.",
      icon: Icons.local_florist,
      color: Colors.pink,
    ),
    PlantInfo(
      nameMs: "Terung",
      nameEn: "Eggplant (Brinjal)",
      idealTemp: "25°C - 32°C",
      idealMoisture: "60% - 80%",
      tipsMs: "Perlukan sokongan kayu bila berbuah. Kerap siram untuk buah yang gebu.",
      tipsEn: "Needs wooden support when fruiting. Water frequently for plump fruits.",
      icon: Icons.egg,
      color: Colors.purple,
    ),
    PlantInfo(
      nameMs: "Lidah Buaya",
      nameEn: "Aloe Vera",
      idealTemp: "20°C - 30°C",
      idealMoisture: "20% - 40%",
      tipsMs: "Sangat sensitif air berlebihan. Biar tanah kering sepenuhnya baru siram.",
      tipsEn: "Sensitive to overwatering. Let soil dry completely before watering again.",
      icon: Icons.filter_hdr,
      color: Colors.teal,
    ),
    PlantInfo(
      nameMs: "Serai",
      nameEn: "Lemongrass",
      idealTemp: "25°C - 35°C",
      idealMoisture: "50% - 70%",
      tipsMs: "Mudah hidup. Suka matahari penuh. Kerapkan ambil batang untuk galak tunas.",
      tipsEn: "Easy to grow. Loves full sun. Harvest stalks frequently to encourage new shoots.",
      icon: Icons.forest,
      color: Colors.lightGreen,
    ),
    PlantInfo(
      nameMs: "Durian",
      nameEn: "Durian",
      idealTemp: "24°C - 33°C",
      idealMoisture: "60% - 80%",
      tipsMs: "Anak pokok perlukan teduhan, pokok dewasa suka panas penuh.",
      tipsEn: "Young trees need shade, mature trees love full sun.",
      icon: Icons.star,
      color: Colors.brown,
    ),
  ];

  List<PlantInfo> displayedPlants = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    displayedPlants = allPlants;
  }

  void _runFilter(String enteredKeyword) {
    List<PlantInfo> results = [];
    if (enteredKeyword.isEmpty) {
      results = allPlants;
    } else {
      results = allPlants.where((plant) {
        final nameToSearch = isMalay ? plant.nameMs : plant.nameEn;
        return nameToSearch.toLowerCase().contains(enteredKeyword.toLowerCase());
      }).toList();
    }
    setState(() {
      displayedPlants = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isMalay ? "Jenis Tanaman" : "Type of Plant"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    isMalay = !isMalay; 
                    _runFilter(_searchController.text); 
                  });
                },
                child: Row(
                  children: [
                    Text(isMalay ? "🇲🇾 MY" : "🇬🇧 EN", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 5),
                    const Icon(Icons.language, size: 18, color: Colors.green),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                labelText: isMalay ? 'Cari Tanaman (cth: Cili)' : 'Search Plant (e.g. Chili)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _runFilter('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // --- LIST VIEW ---
          Expanded(
            child: displayedPlants.isNotEmpty
                ? ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: displayedPlants.length,
                    itemBuilder: (context, index) {
                      final plant = displayedPlants[index];
                      // Pilih nama ikut bahasa
                      final displayName = isMalay ? plant.nameMs : plant.nameEn;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: plant.color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(plant.icon, color: plant.color, size: 30),
                          ),
                          title: Text(
                            displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text(
                            isMalay ? "Suhu: ${plant.idealTemp}" : "Temp: ${plant.idealTemp}",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PlantDetailScreen(plant: plant, isMalay: isMalay),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 50, color: Colors.grey),
                        const SizedBox(height: 10),
                        Text(isMalay ? "Tiada tanaman dijumpai" : "No plants found", style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class PlantDetailScreen extends StatelessWidget {
  final PlantInfo plant;
  final bool isMalay; 

  const PlantDetailScreen({super.key, required this.plant, required this.isMalay});

  @override
  Widget build(BuildContext context) {
    final name = isMalay ? plant.nameMs : plant.nameEn;
    final tips = isMalay ? plant.tipsMs : plant.tipsEn;
    final titleCondition = isMalay ? "Keadaan Normal" : "Normal Conditions";
    final titleTips = isMalay ? "Panduan Penjagaan" : "Care Guide";
    final labelTemp = isMalay ? "Suhu" : "Temp";
    final labelMoist = isMalay ? "Air/Tanah" : "Moisture";

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: plant.color,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: plant.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(plant.icon, size: 80, color: plant.color),
              ),
            ),
            const SizedBox(height: 30),
            
            Text(titleCondition, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoColumn(Icons.thermostat, labelTemp, plant.idealTemp, Colors.red),
                  _buildInfoColumn(Icons.water_drop, labelMoist, plant.idealMoisture, Colors.blue),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Text(titleTips, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info, color: Colors.green[700]),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      tips,
                      style: TextStyle(fontSize: 15, color: Colors.green[900], height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}