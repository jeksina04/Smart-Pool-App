import 'package:flutter/material.dart';
import 'package:flutter_skeleton/util/app_colors.dart';

/// Full-screen white loading view displayed while page API data is loading.
class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }
}
