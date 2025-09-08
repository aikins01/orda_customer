import 'package:flutter/material.dart';
import 'package:line_icons/line_icons.dart';
import 'package:orda_customer/utils/constants.dart';

class FoodShopsView extends StatefulWidget {
  const FoodShopsView({super.key});

  @override
  State<FoodShopsView> createState() => _FoodShopsViewState();
}

class _FoodShopsViewState extends State<FoodShopsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 80.0, left: 16.0, right: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Food & Shops',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ordaPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Browse restaurants and local shops',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: textSecondaryColor,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LineIcons.shoppingBag,
                        size: 80,
                        color: ordaPrimary.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Food & Shops Screen',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}