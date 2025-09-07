import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:line_icons/line_icons.dart';
import 'package:location/location.dart';
import 'package:orda_customer/components/orda_textfield.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/utils/soft_edge/control_point.dart';
import 'package:orda_customer/utils/soft_edge/control_point_type.dart';
import 'package:orda_customer/utils/soft_edge/edge_blur.dart';
import 'package:orda_customer/utils/soft_edge/edge_type.dart';
import 'package:orda_customer/utils/soft_edge/soft_edge_blur.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _destinationController = TextEditingController();
  GoogleMapController? _mapController;
  LocationData? _currentLocation;
  final Location _location = Location();

  static const CameraPosition _defaultPosition = CameraPosition(
    target: LatLng(5.6037, -0.1870),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      final location = await _location.getLocation();
      if (mounted) {
        setState(() {
          _currentLocation = location;
        });

        if (_mapController != null &&
            location.latitude != null &&
            location.longitude != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(location.latitude!, location.longitude!),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final containerHeight = screenHeight * 0.4;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              if (_currentLocation != null &&
                  _currentLocation!.latitude != null &&
                  _currentLocation!.longitude != null) {
                controller.animateCamera(
                  CameraUpdate.newLatLng(
                    LatLng(
                      _currentLocation!.latitude!,
                      _currentLocation!.longitude!,
                    ),
                  ),
                );
              }
            },
            initialCameraPosition: _defaultPosition,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            markers:
                _currentLocation != null &&
                    _currentLocation!.latitude != null &&
                    _currentLocation!.longitude != null
                ? {
                    Marker(
                      markerId: const MarkerId('current_location'),
                      position: LatLng(
                        _currentLocation!.latitude!,
                        _currentLocation!.longitude!,
                      ),
                      infoWindow: const InfoWindow(title: 'Your Location'),
                    ),
                  }
                : {},
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SoftEdgeBlur(
              edges: [
                EdgeBlur(
                  type: EdgeType.topEdge,
                  size: 5,
                  sigma: 30,
                  tileMode: TileMode.clamp,
                  controlPoints: [
                    ControlPoint(position: 0.0, type: ControlPointType.visible),
                    ControlPoint(
                      position: 1.0,
                      type: ControlPointType.transparent,
                    ),
                  ],
                ),
              ],
              child: Container(
                height: containerHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withValues(alpha: 0.0), Colors.white],
                    stops: const [0.0, 0.5],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(36),
                    topRight: Radius.circular(36),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WHERE TO?',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      OrdaTextfield(
                        controller: _destinationController,
                        hintText: 'Enter your destination',
                        backgroundColor: Colors.white,
                        prefixIcon: Icons.circle,
                        prefixIconColor: ordaAccent,
                        suffixIcon: const Padding(
                          padding: EdgeInsets.only(right: 12.0),
                          child: Icon(
                            LineIcons.search,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                        onChanged: (value) {
                          // Handle destination search
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
