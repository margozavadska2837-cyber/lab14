import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const platform = MethodChannel("native/time");

  File? _photo;

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.camera
    );
    if (file != null) {
      setState(() {
        _photo = File(file.path);
      });
    }
  }

  Future<void> _showNativeTime() async {
    try {
      final result = await platform.invokeMethod("getTime");

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape:
            RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                    Icons.access_time,
                    size: 60
                ),
                const SizedBox(height: 10),
                Text(
                  "Native time:\n$result",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22),
                ),
              ],
            ),
            actions: [
              Center(
                child: TextButton(
                  child: const Text("OK"),
                  onPressed: () => Navigator.pop(context),
                ),
              )
            ],
          );
        },
      );
    } catch (e) {
      debugPrint("Native error: $e");
    }
  }

  Widget _buildTopButton() {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: const BorderSide(
                color: Colors.black),
          ),
        ),
        onPressed: _showNativeTime,
        child: const Text(
            "Time Now"
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
            "Flutter Demo Home Page"
        ),
        backgroundColor: Colors.pink,
      ),
      body: Stack(
        children: [
          if (_photo != null)
            Positioned.fill(
              child: Image.file(
                _photo!,
                fit: BoxFit.cover,
              ),
            ),

          Column(
            children: [
              const SizedBox(height: 20),
              _buildTopButton(),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickPhoto,
        backgroundColor: Colors.pinkAccent,
        child: const Icon(
            Icons.camera_alt
        ),
      ),
    );
  }
}
