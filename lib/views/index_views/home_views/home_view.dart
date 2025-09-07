import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_icons/line_icons.dart';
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
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.grey[300],
            child: const Center(
              child: Text(
                'MAP VIEW\n(To be integrated)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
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
                          child: Icon(LineIcons.search, color: Colors.grey, size: 20),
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