import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';

void main() {
  runApp(const ZippyApp());
}

class ZippyApp extends StatelessWidget {
  const ZippyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zippy',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10141D), // Dark navy background
        primaryColor: const Color(0xFF1E88E5),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF10141D),
          elevation: 0,
        ),
      ),
      home: const ZippyHomePage(),
    );
  }
}

class ZippyHomePage extends StatefulWidget {
  const ZippyHomePage({super.key});

  @override
  State<ZippyHomePage> createState() => _ZippyHomePageState();
}

class _ZippyHomePageState extends State<ZippyHomePage> {
  bool _hasPermission = false;
  // Mock data for storage - in a real app, calculate this using path_provider
  final double _storageUsed = 84.2;
  final double _storageTotal = 128.0;

  @override
  void initState() {
    super.initState();
    _checkPermissionStatus();
  }

  Future<void> _checkPermissionStatus() async {
    final status = await Permission.storage.status;
    // For Android 11+ (Manage External Storage) or older versions
    bool granted = status.isGranted || await Permission.manageExternalStorage.isGranted;
    
    setState(() {
      _hasPermission = granted;
    });
  }

  Future<void> _requestPermission() async {
    // Request storage permission
    Map<Permission, PermissionStatus> statuses = await [
      Permission.storage,
      Permission.manageExternalStorage, // For Android 11+
    ].request();

    if (statuses[Permission.storage]!.isGranted || 
        statuses[Permission.manageExternalStorage]!.isGranted) {
      setState(() {
        _hasPermission = true;
      });
    } else {
      // Show settings if permanently denied
      openAppSettings();
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom, 
      allowedExtensions: ['zip']
    );
    if (result != null) {
      // Logic to extract file would go here (same as previous code)
      // For UI demo, we just print
      print("Picked: ${result.files.single.name}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // UPDATED: Replaced settings icon with Logo
        leading: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset('assets/logo.png'), 
        ),
        title: const Text("Zippy", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF232D3F),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey),
                  hintText: "Search ZIP files...",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 25),

            // 2. CONDITIONAL SECTION: Permission Card OR Storage Bar
            if (!_hasPermission) 
              _buildPermissionCard()
            else 
              _buildStorageInfo(),

            const SizedBox(height: 40),

            // 3. Scan Section
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF16202E),
                      shape: BoxShape.circle,
                    ),
                    // UPDATED: Using logo.png instead of generic icon
                    child: Image.asset(
                      'assets/logo.png',
                      width: 60,
                      height: 60,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "No files found yet",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Scan your device to locate and organize\nyour ZIP archives automatically.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _hasPermission ? _pickFile : _requestPermission,
                    icon: const Icon(Icons.search),
                    label: const Text("Scan for ZIPs"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 4. Recent Activities Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Activities",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text("View All", style: TextStyle(color: Color(0xFF1E88E5))),
                ),
              ],
            ),
            
            // 5. Recent File Item (Mock)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2738),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.archive, color: Colors.orange),
                ),
                title: const Text("Project_Assets_v2.zip", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("24.5 MB • 2 hours ago", style: TextStyle(color: Colors.grey, fontSize: 12)),
                trailing: const Icon(Icons.more_vert, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET: The Card shown when permission is DENIED
  Widget _buildPermissionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A364D)),
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF151B26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Storage Access Required",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "To find and manage your archives, Zippy needs permission to access your device storage.",
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _requestPermission,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Allow Access"),
            ),
          )
        ],
      ),
    );
  }

  // WIDGET: The Bar shown when permission is GRANTED
  Widget _buildStorageInfo() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Storage Used", style: TextStyle(fontWeight: FontWeight.w600)),
            Text(
              "$_storageUsed GB / ${_storageTotal.toInt()} GB",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearPercentIndicator(
          lineHeight: 8.0,
          percent: _storageUsed / _storageTotal,
          backgroundColor: const Color(0xFF2A364D),
          progressColor: const Color(0xFF1E88E5),
          barRadius: const Radius.circular(10),
          padding: EdgeInsets.zero,
          animation: true,
        ),
      ],
    );
  }
}