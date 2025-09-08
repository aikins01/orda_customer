import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:line_icons/line_icons.dart';
import 'package:orda_customer/components/orda_textfield.dart';
import 'package:orda_customer/services/location_service.dart';
import 'package:orda_customer/utils/constants.dart';

class SearchDestinationView extends StatefulWidget {
  final TextEditingController destinationController;
  final Function(LatLng, String)? onLocationSelected;

  const SearchDestinationView({
    super.key,
    required this.destinationController,
    this.onLocationSelected,
  });

  @override
  State<SearchDestinationView> createState() => _SearchDestinationViewState();
}

class _SearchDestinationViewState extends State<SearchDestinationView>
    with TickerProviderStateMixin {
  final TextEditingController _fromController = TextEditingController();
  final FocusNode _toFocusNode = FocusNode();
  final LocationService _locationService = LocationService();

  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  List<PlaceSearchResult> _searchResults = [];
  bool _isSearching = false;
  bool _isLoadingLocation = false;
  Timer? _searchTimer;
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _fromController.text = 'Getting current location...';
    _getCurrentLocation();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _slideController.forward();
      _fadeController.forward();
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _toFocusNode.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _fromController.dispose();
    _toFocusNode.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    final locationData = await _locationService.getCurrentLocation();
    if (locationData != null && mounted) {
      _currentLocation = LatLng(
        locationData.latitude!,
        locationData.longitude!,
      );
      final address = await _locationService.reverseGeocode(_currentLocation!);

      if (mounted) {
        setState(() {
          _fromController.text = address ?? 'Current location';
          _isLoadingLocation = false;
        });
      }
    } else if (mounted) {
      setState(() {
        _fromController.text = 'Current location';
        _isLoadingLocation = false;
      });
    }
  }

  void _onDestinationChanged(String query) {
    _searchTimer?.cancel();

    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    _searchTimer = Timer(const Duration(milliseconds: 500), () async {
      final results = await _locationService.searchPlaces(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  void _onPlaceSelected(PlaceSearchResult place) async {
    widget.destinationController.text = place.mainText;

    final location = await _locationService.getPlaceDetails(place.placeId);
    if (location != null && widget.onLocationSelected != null) {
      widget.onLocationSelected!(location, place.description);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _handleExit() async {
    _toFocusNode.unfocus();
    _slideController.reverse();
    _fadeController.reverse();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: _handleExit,
        ),
        title: Hero(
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
                          flightDirection == HeroFlightDirection.pop;
                      final fontSize =
                          Tween<double>(
                                begin: isReverse ? 28.0 : 20.0,
                                end: isReverse ? 20.0 : 28.0,
                              )
                              .animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeInOutCubic,
                                ),
                              )
                              .value;

                      return Container(
                        width: MediaQuery.of(flightContext).size.width,
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        alignment: Alignment.centerLeft,
                        child: Transform.scale(
                          scale: 1.0,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'WHERE TO?',
                            style: GoogleFonts.poppins(
                              fontSize: fontSize,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                              letterSpacing: 1.2,
                              height: 1.0,
                            ),
                            overflow: TextOverflow.visible,
                            softWrap: false,
                            maxLines: 1,
                          ),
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.black,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            _handleExit();
          }
        },
        child: AnimatedBuilder(
          animation: _slideController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 24.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Hero(
                          tag: 'search_container',
                          flightShuttleBuilder:
                              (
                                flightContext,
                                animation,
                                flightDirection,
                                fromHeroContext,
                                toHeroContext,
                              ) {
                                final progress = animation.value;
                                final showFromInput =
                                    flightDirection == HeroFlightDirection.push
                                    ? progress > 0.2
                                    : progress < 0.8;

                                return Material(
                                  color: Colors.transparent,
                                  child: SizedBox(
                                    width:
                                        MediaQuery.of(
                                          flightContext,
                                        ).size.width -
                                        48,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          height: showFromInput ? null : 0,
                                          child: showFromInput
                                              ? Column(
                                                  children: [
                                                    OrdaTextfield(
                                                      controller:
                                                          _fromController,
                                                      hintText:
                                                          'Current location',
                                                      backgroundColor:
                                                          Colors.white,
                                                      prefixIcon: Icons.circle,
                                                      prefixIconColor:
                                                          ordaPrimary,
                                                      onChanged: (value) {},
                                                    ),
                                                    const SizedBox(height: 16),
                                                  ],
                                                )
                                              : null,
                                        ),
                                        OrdaTextfield(
                                          controller:
                                              widget.destinationController,
                                          hintText: 'Enter your destination',
                                          backgroundColor: Colors.white,
                                          prefixIcon: Icons.circle,
                                          prefixIconColor: ordaAccent,
                                          suffixIcon:
                                              flightDirection ==
                                                  HeroFlightDirection.pop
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
                                      ],
                                    ),
                                  ),
                                );
                              },
                          child: Material(
                            color: Colors.transparent,
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                children: [
                                  OrdaTextfield(
                                    controller: _fromController,
                                    hintText: 'Current location',
                                    backgroundColor: Colors.white,
                                    prefixIcon: Icons.circle,
                                    prefixIconColor: ordaPrimary,
                                    onChanged: (value) {},
                                  ),
                                  const SizedBox(height: 16),
                                  OrdaTextfield(
                                    controller: widget.destinationController,
                                    focusNode: _toFocusNode,
                                    hintText: 'Enter your destination',
                                    backgroundColor: Colors.white,
                                    prefixIcon: Icons.circle,
                                    prefixIconColor: ordaAccent,
                                    onChanged: _onDestinationChanged,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.4,
                          ),
                          child: AnimatedBuilder(
                            animation: _fadeController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _fadeAnimation,
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      if (_isSearching) ...[
                                        const Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      ] else if (_searchResults.isNotEmpty) ...[
                                        ..._searchResults.map(
                                          (result) =>
                                              _buildSearchResult(result),
                                        ),
                                      ] else if (widget
                                          .destinationController
                                          .text
                                          .trim()
                                          .isEmpty) ...[
                                        _buildLocationSuggestion(
                                          icon: LineIcons.home,
                                          title: 'Home',
                                          subtitle: 'Add home address',
                                          delay: 0,
                                        ),
                                        _buildLocationSuggestion(
                                          icon: LineIcons.briefcase,
                                          title: 'Work',
                                          subtitle: 'Add work address',
                                          delay: 100,
                                        ),
                                        _buildLocationSuggestion(
                                          icon: LineIcons.mapMarker,
                                          title: 'Set location on map',
                                          subtitle: 'Choose precise location',
                                          delay: 200,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchResult(PlaceSearchResult result) {
    return ListTile(
      leading: SizedBox(
        width: 40,
        height: 40,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            LineIcons.mapMarker,
            color: Colors.grey.shade600,
            size: 20,
          ),
        ),
      ),
      title: Text(
        result.mainText,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
      subtitle: result.secondaryText.isNotEmpty
          ? Text(
              result.secondaryText,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            )
          : null,
      onTap: () => _onPlaceSelected(result),
    );
  }

  Widget _buildLocationSuggestion({
    required IconData icon,
    required String title,
    required String subtitle,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.grey.shade600, size: 20),
              ),
              title: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              subtitle: Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              onTap: () {},
            ),
          ),
        );
      },
    );
  }
}
