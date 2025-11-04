import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/device_bloc.dart';
import '../bloc/device_state.dart';

// Виджет для чтения состояния поиска
class SearchStateBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, SearchState searchState) builder;

  const SearchStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      buildWhen: (previous, current) => previous.searchState != current.searchState,
      builder: (context, state) => builder(context, state.searchState),
    );
  }
}

// Виджет для чтения состояния подключения
class ConnectionStateBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceConnectionState connectionState) builder;

  const ConnectionStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      buildWhen: (previous, current) => previous.connectionState != current.connectionState,
      builder: (context, state) => builder(context, state.connectionState),
    );
  }
}

// Виджет для чтения состояния деталей устройства
class DetailsStateBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DetailsState detailsState) builder;

  const DetailsStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      buildWhen: (previous, current) => previous.detailsState != current.detailsState,
      builder: (context, state) => builder(context, state.detailsState),
    );
  }
}

// Виджет для чтения состояния данных носимого устройства
class WearableDataStateBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, WearableDataState wearableDataState) builder;

  const WearableDataStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      buildWhen: (previous, current) => previous.wearableDataState != current.wearableDataState,
      builder: (context, state) => builder(context, state.wearableDataState),
    );
  }
}

// Виджет для чтения состояния сохраненных устройств
class SavedDevicesStateBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, SavedDevicesState savedDevicesState) builder;

  const SavedDevicesStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      buildWhen: (previous, current) => previous.savedDevicesState != current.savedDevicesState,
      builder: (context, state) => builder(context, state.savedDevicesState),
    );
  }
}

// Комбинированный виджет для чтения нескольких состояний одновременно
class MultiStateBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    SearchState searchState,
    DeviceConnectionState connectionState,
    DetailsState detailsState,
    WearableDataState wearableDataState,
    SavedDevicesState savedDevicesState,
  ) builder;

  const MultiStateBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceAppState>(
      builder: (context, state) => builder(
        context,
        state.searchState,
        state.connectionState,
        state.detailsState,
        state.wearableDataState,
        state.savedDevicesState,
      ),
    );
  }
}

// Виджет для прослушивания изменений состояния поиска
class SearchStateListener extends StatelessWidget {
  final Widget child;
  final void Function(BuildContext context, SearchState searchState) listener;

  const SearchStateListener({
    super.key,
    required this.child,
    required this.listener,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeviceBloc, DeviceAppState>(
      listenWhen: (previous, current) => previous.searchState != current.searchState,
      listener: (context, state) => listener(context, state.searchState),
      child: child,
    );
  }
}

// Виджет для прослушивания изменений состояния подключения
class ConnectionStateListener extends StatelessWidget {
  final Widget child;
  final void Function(BuildContext context, DeviceConnectionState connectionState) listener;

  const ConnectionStateListener({
    super.key,
    required this.child,
    required this.listener,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeviceBloc, DeviceAppState>(
      listenWhen: (previous, current) => previous.connectionState != current.connectionState,
      listener: (context, state) => listener(context, state.connectionState),
      child: child,
    );
  }
}