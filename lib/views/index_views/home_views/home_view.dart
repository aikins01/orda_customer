import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:line_icons/line_icons.dart';
import 'package:location/location.dart';
import 'package:orda_customer/components/orda_textfield.dart';
import 'package:orda_customer/services/location_service.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/utils/soft_edge/control_point.dart';
import 'package:orda_customer/utils/soft_edge/control_point_type.dart';
import 'package:orda_customer/utils/soft_edge/edge_blur.dart';
import 'package:orda_customer/utils/soft_edge/edge_type.dart';
import 'package:orda_customer/utils/soft_edge/soft_edge_blur.dart';
import 'package:orda_customer/views/index_views/home_views/search_destination_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _destinationController = TextEditingController();
  GoogleMapController? _mapController;
  LocationData? _currentLocation;
  final LocationService _locationService = LocationService();
  LatLng? _destinationLocation;
  Set<Marker> _markers = {};
  String? _currentLocationAddress;
  bool _isLoadingLocation = false;
  BitmapDescriptor? _customMarkerIcon;
  final GlobalKey _markerKey = GlobalKey();

  static const CameraPosition _defaultPosition = CameraPosition(
    target: LatLng(5.6037, -0.1870),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _createCustomMarkerBitmap());
    _getCurrentLocation();
  }

  Future<void> _createCustomMarkerBitmap() async {
    try {
      RenderRepaintBoundary boundary =
          _markerKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List? pngBytes = byteData?.buffer.asUint8List();
      if (pngBytes != null) {
        setState(() {
          _customMarkerIcon = BitmapDescriptor.bytes(pngBytes);
        });
        _updateMarkers(); // Call updateMarkers after icon is created
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error capturing widget: $e");
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final locationData = await _locationService.getCurrentLocation();

      if (mounted && locationData != null) {
        setState(() {
          _currentLocation = locationData;
          _isLoadingLocation = false;
        });

        final position = LatLng(
          locationData.latitude!,
          locationData.longitude!,
        );

        final address = await _locationService.reverseGeocode(position);

        if (mounted) {
          setState(() {
            _currentLocationAddress = address;
          });
        }

        _updateMarkers();

        if (_mapController != null) {
          _mapController!.animateCamera(CameraUpdate.newLatLng(position));
        }
      } else if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  void _updateMarkers() {
    Set<Marker> markers = {};

    if (_currentLocation != null && _customMarkerIcon != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(
            _currentLocation!.latitude!,
            _currentLocation!.longitude!,
          ),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: _customMarkerIcon!,
        ),
      );
    }

    if (_destinationLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: _destinationLocation!,
          infoWindow: const InfoWindow(title: 'Destination'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  void _onLocationSelected(LatLng location, String address) {
    _destinationLocation = location;
    _updateMarkers();

    if (_mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(location));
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
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            markers: _markers,
          ),
          Offstage(
            offstage: true,
            child: RepaintBoundary(
              key: _markerKey,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ordaPrimary.withValues(alpha: 0.2),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: ordaPrimary,
                    ),
                    child: const Icon(
                      LineIcons.user,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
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
                      Hero(
                        tag: 'where_to_title',
                        flightShuttleBuilder:
                            (
                              flightContext,
                              animation,
                              flightDirection,
                              fromHeroContext,
                              toHeroContext,
                            ) {
                              return Material(
                                color: Colors.transparent,
                                child: AnimatedBuilder(
                                  animation: animation,
                                  builder: (context, child) {
                                    final isReverse =
                                        flightDirection ==
                                        HeroFlightDirection.pop;
                                    final fontSize =
                                        Tween<double>(
                                              begin: isReverse ? 20.0 : 28.0,
                                              end: isReverse ? 28.0 : 20.0,
                                            )
                                            .animate(
                                              CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeInOut,
                                              ),
                                            )
                                            .value;

                                    return Text(
                                      'WHERE TO?',
                                      style: GoogleFonts.poppins(
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                        letterSpacing: 1.2,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            'WHERE TO?',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      SearchDestinationView(
                                        destinationController:
                                            _destinationController,
                                        onLocationSelected: _onLocationSelected,
                                      ),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    );
                                  },
                              transitionDuration: const Duration(
                                milliseconds: 500,
                              ),
                              reverseTransitionDuration: const Duration(
                                milliseconds: 500,
                              ),
                            ),
                          );
                        },
                        child: AbsorbPointer(
                          child: Hero(
                            tag: 'search_container',
                            flightShuttleBuilder:
                                (
                                  flightContext,
                                  animation,
                                  flightDirection,
                                  fromHeroContext,
                                  toHeroContext,
                                ) {
                                  return Material(
                                    color: Colors.transparent,
                                    child: SizedBox(
                                      width:
                                          MediaQuery.of(
                                            flightContext,
                                          ).size.width -
                                          48,
                                      child: OrdaTextfield(
                                        controller: _destinationController,
                                        hintText: 'Enter your destination',
                                        backgroundColor: Colors.white,
                                        prefixIcon: Icons.circle,
                                        prefixIconColor: ordaAccent,
                                        suffixIcon:
                                            flightDirection ==
                                                HeroFlightDirection.push
                                            ? const Padding(
                                                padding: EdgeInsets.only(
                                                  right: 12.0,
                                                ),
                                                child: Icon(
                                                  LineIcons.search,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                              )
                                            : null,
                                        onChanged: (value) {},
                                      ),
                                    ),
                                  );
                                },
                            child: Material(
                              color: Colors.transparent,
                              child: OrdaTextfield(
                                controller: _destinationController,
                                hintText: _isLoadingLocation
                                    ? 'Getting current location...'
                                    : 'Enter your destination',
                                backgroundColor: Colors.white,
                                prefixIcon: Icons.circle,
                                prefixIconColor: ordaAccent,
                                suffixIcon: _isLoadingLocation
                                    ? const Padding(
                                        padding: EdgeInsets.only(right: 12.0),
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: ordaAccent,
                                          ),
                                        ),
                                      )
                                    : const Padding(
                                        padding: EdgeInsets.only(right: 12.0),
                                        child: Icon(
                                          LineIcons.search,
                                          color: Colors.grey,
                                          size: 20,
                                        ),
                                      ),
                                onChanged: (value) {},
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            LineIcons.golfBall,
                            size: 16,
                            color: ordaAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _isLoadingLocation
                                  ? 'Getting your location...'
                                  : _currentLocationAddress ??
                                        'Location not available',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: ordaAccent,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      )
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
