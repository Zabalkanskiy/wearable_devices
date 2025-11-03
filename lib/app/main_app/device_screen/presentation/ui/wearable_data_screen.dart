import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/device_bloc.dart';
import '../bloc/device_event.dart';
import '../widgets/state_builders.dart';
import '../../../shared/constants/app_colors.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../domain/entities/bluetooth_device.dart';
import '../../domain/entities/wearable_data.dart';

class WearableDataScreen extends StatefulWidget {
  final String deviceId;

  const WearableDataScreen({
    super.key,
    required this.deviceId,
  });

  @override
  State<WearableDataScreen> createState() => _WearableDataScreenState();
}

class _WearableDataScreenState extends State<WearableDataScreen> {
  @override
  void initState() {
    super.initState();
    // Загружаем данные носимого устройства при открытии экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceBloc>().add(LoadWearableData(widget.deviceId, startStreaming: true));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wearable Data'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          WearableDataStateBuilder(
            builder: (context, wearableDataState) {
              return IconButton(
                onPressed: () {
                  context.read<DeviceBloc>().add(LoadWearableData(widget.deviceId, startStreaming: true));
                },
                icon: wearableDataState.isStreaming 
                  ? const Icon(Icons.pause)
                  : const Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      body: WearableDataStateBuilder(
        builder: (context, wearableDataState) {
          if (wearableDataState.isLoading) {
            return _buildLoadingState();
          } else if (wearableDataState.hasData) {
            return _buildWearableData(wearableDataState.device!, wearableDataState.wearableData!);
          } else if (wearableDataState.errorMessage != null) {
            return _buildErrorState(wearableDataState.errorMessage!);
          } else {
            return _buildLoadingState();
          }
        },
      ),
    );
  }

  Widget _buildWearableData(BluetoothDevice device, WearableData wearableData) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<DeviceBloc>().add(LoadWearableData(widget.deviceId, startStreaming: false));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDeviceHeader(device, wearableData),
            const SizedBox(height: 24),
            _buildDataGrid(wearableData),
            const SizedBox(height: 24),
            if (wearableData.heartRate != null) ...[
              _buildHeartRateSection(wearableData.heartRate!),
              const SizedBox(height: 24),
            ],
            if (wearableData.steps != null) ...[
              _buildStepsSection(wearableData.steps!),
              const SizedBox(height: 24),
            ],
            if (wearableData.sleep != null) ...[
              _buildSleepSection(wearableData.sleep!),
              const SizedBox(height: 24),
            ],
            if (wearableData.battery != null) ...[
              _buildBatterySection(wearableData.battery!),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceHeader(BluetoothDevice device, WearableData wearableData) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    device.type.toLowerCase().contains('watch') ? Icons.watch : Icons.fitness_center,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.displayName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        device.type,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                WearableDataStateBuilder(
                  builder: (context, wearableDataState) {
                    if (wearableDataState.isStreaming) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Live',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.textSecondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Static',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Last updated: ${_formatDateTime(wearableData.lastUpdated)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataGrid(WearableData wearableData) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      //childAspectRatio: 1.4,
      children: [
        if (wearableData.heartRate != null)
          _buildQuickStatCard(
            icon: Icons.favorite,
            title: 'Heart Rate',
            value: '${wearableData.heartRate!.currentBpm}',
            unit: 'BPM',
            status: wearableData.heartRate!.status,
            color: _getHeartRateColor(wearableData.heartRate!.currentBpm),
          ),
        if (wearableData.steps != null)
          _buildQuickStatCard(
            icon: Icons.directions_walk,
            title: 'Steps',
            value: '${wearableData.steps!.currentSteps}',
            unit: 'steps',
            status: wearableData.steps!.goalAchieved ? 'Goal achieved!' : '${(wearableData.steps!.progressPercentage).toInt()}%',
            color: wearableData.steps!.goalAchieved ? AppColors.success : AppColors.primary,
          ),
        if (wearableData.battery != null)
          _buildQuickStatCard(
            icon: Icons.battery_std,
            title: 'Battery',
            value: '${wearableData.battery!.percentage}',
            unit: '%',
            status: wearableData.battery!.status,
            color: _getBatteryColor(wearableData.battery!.percentage),
          ),
        if (wearableData.sleep != null)
          _buildQuickStatCard(
            icon: Icons.bedtime,
            title: 'Sleep Score',
            value: '${wearableData.sleep!.sleepScore}',
            unit: '/100',
            status: wearableData.sleep!.quality,
            color: _getSleepColor(wearableData.sleep!.sleepScore),
          ),
      ],
    );
  }

  Widget _buildQuickStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required String status,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 2),
                    Text(
                      unit,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              status,
              style: TextStyle(
                fontSize: 9,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeartRateSection(HeartRateData heartRate) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite, color: _getHeartRateColor(heartRate.currentBpm)),
                const SizedBox(width: 8),
                const Text(
                  'Heart Rate Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatItem('Current', '${heartRate.currentBpm} BPM')),
                Expanded(child: _buildStatItem('Average', '${heartRate.averageBpm} BPM')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatItem('Min Today', '${heartRate.minBpm} BPM')),
                Expanded(child: _buildStatItem('Max Today', '${heartRate.maxBpm} BPM')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsSection(StepsData steps) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_walk, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'Activity Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Progress bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${steps.currentSteps} / ${steps.goalSteps} steps',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${steps.progressPercentage.toInt()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: steps.progressPercentage / 100,
                    backgroundColor: AppColors.textSecondary.withValues(alpha: 0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      steps.goalAchieved ? AppColors.success : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatItem('Distance', '${steps.distanceKm.toStringAsFixed(1)} km')),
                Expanded(child: _buildStatItem('Calories', '${steps.caloriesBurned} kcal')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepSection(SleepData sleep) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bedtime, color: _getSleepColor(sleep.sleepScore)),
                const SizedBox(width: 8),
                const Text(
                  'Sleep Analysis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sleep Score: ${sleep.sleepScore}/100',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getSleepColor(sleep.sleepScore).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          sleep.quality,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getSleepColor(sleep.sleepScore),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem('Total Sleep', _formatDuration(sleep.totalSleep))),
                      Expanded(child: _buildStatItem('Deep Sleep', _formatDuration(sleep.deepSleep))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem('Light Sleep', _formatDuration(sleep.lightSleep))),
                      Expanded(child: _buildStatItem('REM Sleep', _formatDuration(sleep.remSleep))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatItem('Bedtime', _formatTime(sleep.bedTime))),
                Expanded(child: _buildStatItem('Wake Time', _formatTime(sleep.wakeTime))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatterySection(BatteryData battery) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  battery.isCharging ? Icons.battery_charging_full : Icons.battery_std,
                  color: _getBatteryColor(battery.percentage),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Battery Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${battery.percentage}%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _getBatteryColor(battery.percentage),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getBatteryColor(battery.percentage).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          battery.status,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getBatteryColor(battery.percentage),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: battery.percentage / 100,
                    backgroundColor: AppColors.textSecondary.withValues(alpha: 0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(_getBatteryColor(battery.percentage)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (battery.estimatedTimeLeft != null)
                  Expanded(child: _buildStatItem('Time Left', _formatDuration(battery.estimatedTimeLeft!))),
                Expanded(child: _buildStatItem('Last Charged', _formatRelativeTime(battery.lastCharged))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          SizedBox(height: 16),
          Text(
            'Loading wearable data...',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Data',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Retry',
              onPressed: () {
                context.read<DeviceBloc>().add(LoadWearableData(widget.deviceId, startStreaming: true));
              },
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Go Back',
              onPressed: () {
                context.pop();
              },
              backgroundColor: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Color _getHeartRateColor(int bpm) {
    if (bpm < 60 || bpm > 100) return AppColors.error;
    return AppColors.success;
  }

  Color _getBatteryColor(int percentage) {
    if (percentage <= 10) return AppColors.error;
    if (percentage <= 20) return Colors.orange;
    if (percentage <= 50) return Colors.amber;
    return AppColors.success;
  }

  Color _getSleepColor(int score) {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return Colors.orange;
    return AppColors.error;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}