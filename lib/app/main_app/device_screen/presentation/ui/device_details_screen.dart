import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/device_bloc.dart';
import '../bloc/device_event.dart';
import '../widgets/state_builders.dart';
import '../../../shared/constants/app_colors.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../domain/entities/bluetooth_device.dart';

class DeviceDetailsScreen extends StatefulWidget {
  final String deviceId;

  const DeviceDetailsScreen({
    super.key,
    required this.deviceId,
  });

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // Загружаем детали устройства при открытии экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceBloc>().add(LoadDeviceDetails(widget.deviceId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              context.read<DeviceBloc>().add(LoadDeviceDetails(widget.deviceId));
            },
            icon: const Icon(Icons.refresh),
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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Connected to ${connectionState.connectedDevice!.displayName}'),
                    backgroundColor: AppColors.success,
                    duration: const Duration(seconds: 2),
                  ),
                );
                // Автоматически загружаем детали после подключения
                context.read<DeviceBloc>().add(LoadDeviceDetails(widget.deviceId));
              }
            },
            child: DetailsStateBuilder(
              builder: (context, detailsState) {
                if (detailsState.isLoading) {
                  return _buildLoadingState();
                } else if (detailsState.hasDetails) {
                  return _buildDeviceDetails(detailsState.device!, detailsState.details!);
                } else if (detailsState.errorMessage != null) {
                  return _buildErrorState(detailsState.errorMessage!);
                } else {
                  return _buildLoadingState();
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceDetails(BluetoothDevice device, Map<String, dynamic> details) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDeviceHeader(device),
          const SizedBox(height: 24),
          _buildConnectionSection(device),
          const SizedBox(height: 24),
          _buildDeviceInfoSection(device),
          const SizedBox(height: 24),
          _buildServicesSection(details),
          const SizedBox(height: 24),
          _buildTechnicalDetailsSection(device, details),
        ],
      ),
    );
  }

  Widget _buildDeviceHeader(BluetoothDevice device) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            _buildDeviceIcon(device),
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
                  const SizedBox(height: 8),
                  ConnectionStateBuilder(
                    builder: (context, connectionState) {
                      final isConnected = connectionState.isConnectedTo(device.id);
                      return Row(
                        children: [
                          Icon(
                            isConnected ? Icons.bluetooth_connected : Icons.bluetooth,
                            size: 16,
                            color: isConnected ? AppColors.success : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isConnected ? 'Connected' : 'Disconnected',
                            style: TextStyle(
                              fontSize: 14,
                              color: isConnected ? AppColors.success : AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            if (device.isWearableDevice)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Wearable',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionSection(BluetoothDevice device) {
    final isMockDevice = device.id.startsWith('mock_');
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ConnectionStateBuilder(
              builder: (context, connectionState) {
                final isConnected = connectionState.isConnectedTo(device.id);
                final isConnecting = connectionState.isConnectingTo(device.id);
                
                if (isConnecting) {
                  return const Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Connecting...',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                }
                
                if (isConnected) {
                  return Column(
                    children: [
                      if (isMockDevice) ...[
                        CustomButton(
                          text: 'View Wearable Data',
                          onPressed: () {
                            context.push('/wearable-data/${device.id}');
                          },
                          icon: Icons.analytics,
                          backgroundColor: AppColors.success,
                        ),
                        const SizedBox(height: 12),
                      ],
                      CustomButton(
                        text: 'Disconnect',
                        onPressed: () {
                          context.read<DeviceBloc>().add(DisconnectFromDevice(device.id));
                        },
                        backgroundColor: AppColors.error,
                      ),
                    ],
                  );
                } else {
                  return CustomButton(
                    text: isMockDevice ? 'Start Demo' : 'Connect',
                    onPressed: () {
                      context.read<DeviceBloc>().add(ConnectToDevice(device.id));
                    },
                    icon: isMockDevice ? Icons.play_arrow : Icons.bluetooth,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceInfoSection(BluetoothDevice device) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Device Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Device ID', device.id),
            _buildInfoRow('Name', device.name),
            if (device.localName != null)
              _buildInfoRow('Local Name', device.localName!),
            _buildInfoRow('Signal Strength', '${device.rssi} dBm (${device.signalStrengthDescription})'),
            _buildInfoRow('Connectable', device.isConnectable ? 'Yes' : 'No'),
            _buildInfoRow('Last Seen', _formatDateTime(device.lastSeen)),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(Map<String, dynamic> details) {
    final services = details['services'] as List<dynamic>? ?? [];
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Services (${services.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (services.isEmpty)
              const Text(
                'No services discovered',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              )
            else
              ...services.map((service) => _buildServiceItem(service)),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalDetailsSection(BluetoothDevice device, Map<String, dynamic> details) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Technical Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Connection State', details['connectionState'] ?? 'Unknown'),
            _buildInfoRow('MTU', '${details['mtu'] ?? 'Unknown'} bytes'),
            _buildInfoRow('Service UUIDs', device.serviceUuids.isNotEmpty ? device.serviceUuids.join(', ') : 'None'),
            if (device.serviceData.isNotEmpty)
              _buildInfoRow('Service Data', device.serviceData.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(dynamic service) {
    final uuid = service['uuid'] as String? ?? 'Unknown';
    final isPrimary = service['isPrimary'] as bool? ?? false;
    final characteristics = service['characteristics'] as List<dynamic>? ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  uuid,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (isPrimary)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Primary',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (characteristics.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${characteristics.length} characteristics',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 32,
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
              'Error Loading Device',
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
                context.read<DeviceBloc>().add(LoadDeviceDetails(widget.deviceId));
              },
            ),
          ],
        ),
      ),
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
            'Loading device details...',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}