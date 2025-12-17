import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const GeoFinderApp());
}

class GeoFinderApp extends StatelessWidget {
  const GeoFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GeoFinderPage(),
    );
  }
}

class GeoFinderPage extends StatefulWidget {
  const GeoFinderPage({super.key});

  @override
  State<GeoFinderPage> createState() => _GeoFinderPageState();
}

class _GeoFinderPageState extends State<GeoFinderPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  // 📍 ШУТИС МХТС – яг барилга дээр
  static const LatLng shutisMHTS = LatLng(47.91885, 106.91695);

  LatLng _center = shutisMHTS;
  double _zoom = 18;

  List<Marker> _markers = [
  Marker(
    point: LatLng(47.920294763657, 106.9657315048986),
    width: 60,
    height: 60,
    child: Column(
      children: const [
        Icon(
          Icons.location_pin,
          color: Colors.red,
          size: 44,
        ),
      ],
    ),
  ),
];


  // 🔎 SEARCH LOCATION (OpenStreetMap – Nominatim)
  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=$query'
      '&format=json'
      '&addressdetails=1'
      '&limit=1',
    );

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'geo_finder_flutter_app',
        'Accept-Language': 'en',
      },
    );

    if (response.statusCode != 200) return;

    final List data = json.decode(response.body);
    if (data.isEmpty) return;

    final item = data.first;

    final lat = double.parse(item['lat']);
    final lon = double.parse(item['lon']);
    final center = LatLng(lat, lon);

    final List bbox = item['boundingbox'];
    final south = double.parse(bbox[0]);
    final north = double.parse(bbox[1]);
    final west = double.parse(bbox[2]);
    final east = double.parse(bbox[3]);

    setState(() {
      _center = center;
      _markers = [
        Marker(
          point: center,
          width: 50,
          height: 50,
          child: const Icon(
            Icons.location_pin,
            color: Colors.red,
            size: 44,
          ),
        ),
      ];
    });

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(
          LatLng(south, west),
          LatLng(north, east),
        ),
        padding: const EdgeInsets.all(40),
      ),
    );
  }

  // ➕ ZOOM IN
  void _zoomIn() {
    _zoom += 1;
    _mapController.move(_center, _zoom);
  }

  // ➖ ZOOM OUT
  void _zoomOut() {
    _zoom -= 1;
    _mapController.move(_center, _zoom);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 🔍 SEARCH BAR
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(blurRadius: 6, color: Colors.black12),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search country, city, place',
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _searchLocation(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios),
                        onPressed: _searchLocation,
                      ),
                    ],
                  ),
                ),

                // 🗺 MAP
                Expanded(
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _center,
                      initialZoom: _zoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.drag |
                            InteractiveFlag.doubleTapZoom,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.map_lab',
                      ),
                      MarkerLayer(markers: _markers),
                    ],
                  ),
                ),
              ],
            ),

            // ➕ / ➖ ZOOM BUTTONS
            Positioned(
              right: 16,
              bottom: 40,
              child: Column(
                children: [
                  FloatingActionButton(
                    heroTag: 'zoom_in',
                    mini: true,
                    onPressed: _zoomIn,
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'zoom_out',
                    mini: true,
                    onPressed: _zoomOut,
                    child: const Icon(Icons.remove),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
