import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/device_bloc.dart';
import '../bloc/device_event.dart';
import '../bloc/device_state.dart';
import '../widgets/state_builders.dart';
import '../../../shared/constants/app_colors.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../domain/entities/bluetooth_device.dart';

class DeviceSearchScreen extends StatefulWidget {
  const DeviceSearchScreen({super.key});

  @override
  State<DeviceSearchScreen> createState() => _DeviceSearchScreenState();
}

class _DeviceSearchScreenState extends State<DeviceSearchScreen> {
  @override
  void initState() {
    super.initState();
    // Автоматически начинаем сканирование при открытии экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceBloc>().add(StartScanningDevices());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Search'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          SearchStateBuilder(
            builder: (context, searchState) {
              if (searchState.isScanning) {
                return IconButton(
                  onPressed: () {
                    context.read<DeviceBloc>().add(StopScanningDevices());
                  },
                  icon: const Icon(Icons.stop),
                );
              } else {
                return IconButton(
                  onPressed: () {
                    context.read<DeviceBloc>().add(StartScanningDevices());
                  },
                  icon: const Icon(Icons.refresh),
                );
              }
            },
          ),
        ],
      ),
      body: MultiStateBuilder(
        builder: (context, searchState, connectionState, detailsState, wearableDataState, savedDevicesState) {
          return ConnectionStateListener(
            listener: (context, connectionState) {
              if (connectionState.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(connectionState.errorMessage!),
                    backgroundColor: AppColors.error,
                  ),
                );
              } else if (connectionState.hasConnectedDevice) {
                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(
                //     content: Text('Connected to ${connectionState.connectedDevice!.displayName}'),
                //     backgroundColor: AppColors.success,
                //   ),
                // );
              }
            },
            child: SearchStateListener(
              listener: (context, searchState) {
                if (searchState.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(searchState.errorMessage!),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: Column(
                children: [
                  _buildHeader(searchState),
                  Expanded(child: _buildContent(searchState, connectionState)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(SearchState searchState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          bottom: BorderSide(color: AppColors.textSecondary, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.bluetooth_searching, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getStatusText(searchState),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (searchState.isScanning)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Found ${searchState.devices.length} device(s)',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(SearchState searchState, DeviceConnectionState connectionState) {
    if (searchState.needsPermissions) {
      return _buildPermissionRequired(searchState);
    } else if (searchState.needsBluetooth) {
      return _buildBluetoothDisabled(searchState);
    } else if (searchState.hasDevices) {
      return _buildDeviceList(searchState, connectionState);
    } else if (searchState.isScanning) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    } else {
      return _buildEmptyState();
    }
  }

  Widget _buildPermissionRequired(SearchState searchState) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bluetooth_disabled,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Bluetooth Permissions Required',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              searchState.errorMessage ?? 'Bluetooth permissions are required to scan for devices',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Grant Permissions',
              onPressed: () {
                context.read<DeviceBloc>().add(RequestBluetoothPermissions());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBluetoothDisabled(SearchState searchState) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bluetooth_disabled,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Bluetooth Disabled',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              searchState.errorMessage ?? 'Please enable Bluetooth to scan for devices',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Try Again',
              onPressed: () {
                context.read<DeviceBloc>().add(StartScanningDevices());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceList(SearchState searchState, DeviceConnectionState connectionState) {
    final devices = searchState.devices;
    if (devices.isEmpty) {
      return _buildEmptyState();
    }

    // Разделяем устройства на mock и реальные
    final mockDevices = devices.where((device) => device.id.startsWith('mock_')).toList();
    final realDevices = devices.where((device) => !device.id.startsWith('mock_')).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Mock устройства (демо)
        if (mockDevices.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.science, color: AppColors.warning, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Demo Devices',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Simulated Data',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...mockDevices.map((device) => _buildDeviceCard(device, connectionState, isMock: true)),
          const SizedBox(height: 16),
        ],
        
        // Реальные Bluetooth устройства
        if (realDevices.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Row(
              children: [
                Icon(Icons.bluetooth, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Bluetooth Devices',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          ...realDevices.map((device) => _buildDeviceCard(device, connectionState, isMock: false)),
        ],
        
        // Если только mock устройства
        if (mockDevices.isNotEmpty && realDevices.isEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                const Icon(Icons.bluetooth_searching, color: AppColors.textSecondary, size: 32),
                const SizedBox(height: 8),
                const Text(
                  'No Real Bluetooth Devices Found',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Make sure your wearable device is in pairing mode.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Try the demo devices above to see how the app works!',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.warning,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bluetooth_searching,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No Devices Found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Make sure your wearable device is in pairing mode and try scanning again.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Start Scanning',
              onPressed: () {
                context.read<DeviceBloc>().add(StartScanningDevices());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceCard(BluetoothDevice device, DeviceConnectionState connectionState, {required bool isMock}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // if (isMock && device.isConnected) {
          //   // Если это подключенное mock устройство, переходим к данным
          //   context.push('/wearable-data/${device.id}');
          // } else {
            // Иначе переходим к деталям устройства
            context.push('/device-details/${device.id}');
          //}
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildDeviceIcon(device),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            device.displayName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isMock)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'DEMO',
                              style: TextStyle(
                                fontSize: 8,
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      device.type,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.signal_cellular_alt,
                          size: 16,
                          color: _getSignalColor(device.rssi),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${device.rssi} dBm (${device.signalStrengthDescription})',
                          style: TextStyle(
                            fontSize: 12,
                            color: _getSignalColor(device.rssi),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  if (connectionState.isConnectedTo(device.id)) ...[
                    if (isMock)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.analytics,
                          color: AppColors.success,
                          size: 20,
                        ),
                      )
                    else
                      const Icon(
                        Icons.bluetooth_connected,
                        color: AppColors.success,
                      ),
                  ] else if (connectionState.isConnectingTo(device.id))
                    Container(
                      padding: const EdgeInsets.all(8),
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () {
                        context.read<DeviceBloc>().add(ConnectToDevice(device.id));
                      },
                      icon: Icon(
                        isMock ? Icons.play_arrow : Icons.bluetooth,
                        color: AppColors.primary,
                      ),
                    ),
                  const SizedBox(height: 4),
                  if (device.isWearableDevice)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Wearable',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceIcon(BluetoothDevice device) {
    IconData iconData;
    Color iconColor = AppColors.primary;

    switch (device.type.toLowerCase()) {
      case 'smartwatch':
        iconData = Icons.watch;
        break;
      case 'fitness band':
      case 'fitness tracker':
      case 'wearable device':
        iconData = Icons.fitness_center;
        break;
      case 'headphones':
      case 'audio device':
        iconData = Icons.headphones;
        break;
      case 'speaker':
        iconData = Icons.speaker;
        break;
      case 'input device':
        iconData = Icons.keyboard;
        break;
      case 'smartphone':
        iconData = Icons.phone_android;
        break;
      case 'smart device':
        iconData = Icons.devices;
        break;
      case 'unknown device':
        iconData = Icons.device_unknown;
        iconColor = AppColors.textSecondary;
        break;
      default:
        iconData = Icons.bluetooth;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 24,
      ),
    );
  }

  Color _getSignalColor(int rssi) {
    if (rssi >= -50) return AppColors.success;
    if (rssi >= -60) return Colors.orange;
    if (rssi >= -70) return Colors.amber;
    return AppColors.error;
  }

  String _getStatusText(SearchState searchState) {
    if (searchState.isScanning) {
      return 'Scanning for devices...';
    } else if (searchState.hasDevices && !searchState.isScanning) {
      return 'Scan completed';
    } else if (searchState.needsPermissions) {
      return 'Permissions required';
    } else if (searchState.needsBluetooth) {
      return 'Bluetooth disabled';
    } else {
      return 'Ready to scan';
    }
  }
}