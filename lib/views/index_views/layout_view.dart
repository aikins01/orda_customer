import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:line_icons/line_icons.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/views/index_views/home_views/home_view.dart';
import 'package:orda_customer/views/index_views/food_shops_views/food_shops_view.dart';
import 'package:orda_customer/views/index_views/community_views/community_view.dart';

class MainLayoutView extends StatefulWidget {
  const MainLayoutView({super.key});

  @override
  State<MainLayoutView> createState() => _MainLayoutViewState();
}

class _MainLayoutViewState extends State<MainLayoutView> {
  final GlobalKey<ScaffoldState> globalScaffoldKey = GlobalKey<ScaffoldState>();
  late PageController _pageController;
  int currentIndex = 0;

  final List<Widget> _pages = const [
    HomeView(),
    FoodShopsView(),
    CommunityView(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: globalScaffoldKey,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            children: _pages,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
          _buildFloatingMenuButton(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: (int index) {
          setState(() {
            currentIndex = index;
            _pageController.jumpToPage(index);
          });
        },
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ordaPrimary,
        unselectedItemColor: textSecondaryColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LineIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(LineIcons.shoppingBag),
            label: 'Food & Shops',
          ),
          BottomNavigationBarItem(
            icon: Icon(LineIcons.users),
            label: 'Community',
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingMenuButton() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      right: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              padding: const EdgeInsets.all(8),
              onPressed: () {
                // Handle menu/profile tap
              },
              icon: Icon(
                LineIcons.bars,
                color: Colors.black,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}