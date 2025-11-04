import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth_screen/presentation/bloc/auth_bloc.dart';
import '../../../auth_screen/presentation/bloc/auth_event.dart';
import '../../../device_screen/presentation/bloc/device_bloc.dart';
import '../../../device_screen/presentation/bloc/device_event.dart';
import '../../../device_screen/presentation/bloc/device_state.dart';
import '../../../device_screen/domain/entities/bluetooth_device.dart';
import '../../../shared/constants/app_colors.dart';
import '../../../shared/widgets/custom_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Загружаем сохраненные устройства при инициализации
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceBloc>().add(LoadSavedDevices());
      context.read<DeviceBloc>().add(AutoConnectToSavedDevices());
    });
  }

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
      body: BlocBuilder<DeviceBloc, DeviceAppState>(
        builder: (context, state) {
          return SingleChildScrollView(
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
                  'Manage your connected wearable devices.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Секция подключенных устройств
                if (state.connectionState.hasConnectedDevices)
                  _buildConnectedDevicesSection(state.connectionState.connectedDevices),
                
                // Секция сохраненных устройств
                if (state.savedDevicesState.hasSavedDevices)
                  _buildSavedDevicesSection(state.savedDevicesState.savedDevices, state.connectionState),
                
                // Кнопка поиска устройств
                CustomButton(
                  text: 'Search for Devices',
                  onPressed: () {
                    context.push('/device-search');
                  },
                  icon: Icons.bluetooth_searching,
                ),
                const SizedBox(height: 16),
                
                // Карточки функций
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
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectedDevicesSection(List<BluetoothDevice> connectedDevices) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Connected Devices (${connectedDevices.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            if (connectedDevices.length > 1)
              TextButton(
                onPressed: () {
                  _showDisconnectAllDialog(context, connectedDevices);
                },
                child: const Text(
                  'Disconnect All',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...connectedDevices.map((device) => _buildDeviceCard(
          device, 
          isConnected: true,
          showDisconnectButton: true,
        )),
        const SizedBox(height: 24),
      ],
    );
  }

  void _showDisconnectAllDialog(BuildContext context, List<BluetoothDevice> devices) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Disconnect All Devices'),
          content: Text('Are you sure you want to disconnect all ${devices.length} devices?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                for (final device in devices) {
                  context.read<DeviceBloc>().add(DisconnectFromDevice(device.id));
                }
              },
              child: const Text(
                'Disconnect All',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSavedDevicesSection(List<BluetoothDevice> savedDevices, DeviceConnectionState connectionState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recently Connected',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                context.push('/device-search');
              },
              child: const Text(
                'See All',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...savedDevices.take(3).map((device) => _buildDeviceCard(
          device,
          isConnected: connectionState.isConnectedTo(device.id),
          isConnecting: connectionState.isConnectingTo(device.id),
        )),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDeviceCard(BluetoothDevice device, {
    bool isConnected = false, 
    bool isConnecting = false,
    bool showDisconnectButton = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (isConnected) {
            // Если устройство подключено, переходим к данным
            if (device.id.startsWith('mock_')) {
              context.push('/wearable-data/${device.id}');
            } else {
              context.push('/device-details/${device.id}');
            }
          } else {
            // Если не подключено, переходим к деталям устройства
            context.push('/device-details/${device.id}');
          }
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
                        if (device.id.startsWith('mock_'))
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
                          isConnected ? Icons.bluetooth_connected : Icons.bluetooth,
                          size: 16,
                          color: isConnected ? AppColors.success : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isConnected ? 'Connected' : 'Last seen: ${_formatLastSeen(device.lastSeen)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isConnected ? AppColors.success : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  if (isConnected && showDisconnectButton)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            device.id.startsWith('mock_') ? Icons.analytics : Icons.bluetooth_connected,
                            color: AppColors.success,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            _showDisconnectDialog(context, device);
                          },
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.error,
                            size: 20,
                          ),
                          tooltip: 'Disconnect',
                        ),
                      ],
                    )
                  else if (isConnected)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        device.id.startsWith('mock_') ? Icons.analytics : Icons.bluetooth_connected,
                        color: AppColors.success,
                        size: 20,
                      ),
                    )
                  else if (isConnecting)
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
                        device.id.startsWith('mock_') ? Icons.play_arrow : Icons.bluetooth,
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

  void _showDisconnectDialog(BuildContext context, BluetoothDevice device) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Disconnect Device'),
          content: Text('Are you sure you want to disconnect from ${device.displayName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<DeviceBloc>().add(DisconnectFromDevice(device.id));
              },
              child: const Text(
                'Disconnect',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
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

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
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