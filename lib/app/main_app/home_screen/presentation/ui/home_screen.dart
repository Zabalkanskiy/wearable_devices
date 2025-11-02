import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth_screen/presentation/bloc/auth_bloc.dart';
import '../../../auth_screen/presentation/bloc/auth_event.dart';
import '../../../shared/constants/app_colors.dart';
import '../../../shared/widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wearable Devices Manager'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            const Icon(
              Icons.watch,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to Wearable Devices Manager!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Authentication module has been successfully implemented.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Search for Devices',
              onPressed: () {
                context.push('/device-search');
              },
              icon: Icons.bluetooth_searching,
            ),
            const SizedBox(height: 16),
            const _FeatureCard(
              title: 'Device Search',
              description: 'Search and connect to wearable devices',
              icon: Icons.search,
              isImplemented: true,
            ),
            const SizedBox(height: 12),
            const _FeatureCard(
              title: 'Device Details',
              description: 'View detailed information about connected devices',
              icon: Icons.info_outline,
              isImplemented: true,
            ),
            const SizedBox(height: 12),
            const _FeatureCard(
              title: 'Authentication',
              description: 'Secure login with email/password and registration',
              icon: Icons.security,
              isImplemented: true,
            ),
            const SizedBox(height: 24), // Добавляем отступ снизу
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isImplemented;

  const _FeatureCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isImplemented,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isImplemented ? AppColors.success : AppColors.textSecondary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 32,
            color: isImplemented ? AppColors.success : AppColors.textSecondary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isImplemented)
            const Icon(
              Icons.check_circle,
              color: AppColors.success,
            )
          else
            const Icon(
              Icons.hourglass_empty,
              color: AppColors.textSecondary,
            ),
        ],
      ),
    );
  }
}