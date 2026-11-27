import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];
  
  String _location = 'Localização ainda não obtida';
  LatLng? _point;

  Future<void> _getLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      setState(() => _location = 'GPS desativado. Ative a localização.');
      return;
    }
    //permissões
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => _location = 'Permissão de localização negada.');
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _point = LatLng(pos.latitude, pos.longitude);
      _location = 'Latitude: ${pos.latitude}\nLongitude: ${pos.longitude}';
    });
  }

  //adicionar a imagem
  Future<void> _addImages() async {
    final picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) setState(() => _images.addAll(picked));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Localização e Imagens')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                //Os dois botões
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _getLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Minha localização'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addImages,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Adicionar imagens'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(_location, textAlign: TextAlign.center),
            if (_point != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: FlutterMap(
                  key: ValueKey(_point),
                  options: MapOptions(initialCenter: _point!, initialZoom: 16),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.flutter_firebase_maps',
                    ),
                    MarkerLayer(markers: [
                      Marker(
                        point: _point!,
                        width: 48,
                        height: 48,
                        alignment: Alignment.topCenter,
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 48),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _images.length,
                itemBuilder: (_, i) =>
                    Image.file(File(_images[i].path), fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}