import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/data/bluetooth_service.dart';

part 'connection_event.dart';
part 'connection_state.dart';

/// BLoC responsible for managing the Nearby Connections lifecycle
/// (permissions, advertising, discovery, connection, disconnection).
class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  final BluetoothService _bluetoothService;

  late final StreamSubscription<BluetoothConnectionState> _connectionSub;

  ConnectionBloc({required BluetoothService bluetoothService})
      : _bluetoothService = bluetoothService,
        super(ConnectionInitial()) {
    // -----------------------------------------------------------------------
    // Event handlers
    // -----------------------------------------------------------------------
    on<CheckPermissionsEvent>(_onCheckPermissions);
    on<StartAdvertisingEvent>(_onStartAdvertising);
    on<StartDiscoveryEvent>(_onStartDiscovery);
    on<ConnectionStateChangedEvent>(_onConnectionStateChanged);
    on<DisconnectEvent>(_onDisconnect);

    // -----------------------------------------------------------------------
    // Subscribe to the service's connection state stream
    // -----------------------------------------------------------------------
    _connectionSub = _bluetoothService.connectionStateStream.listen(
      (btState) => add(ConnectionStateChangedEvent(btState)),
    );
  }

  // -------------------------------------------------------------------------
  // Handlers
  // -------------------------------------------------------------------------

  Future<void> _onCheckPermissions(
    CheckPermissionsEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    try {
      final granted = await _bluetoothService.checkPermissions();
      if (!granted) {
        emit(ConnectionPermissionDenied());
        return;
      }

      // Permissions granted — start both advertising and discovery.
      // Nearby Connections allows doing both simultaneously with
      // P2P_POINT_TO_POINT. Whichever phone finds the other first
      // will initiate the connection automatically.
      emit(ConnectionSearching());
      await _bluetoothService.startAdvertising('Valentine');
      await _bluetoothService.startDiscovery('Valentine');
    } catch (e) {
      emit(ConnectionError('Erro ao verificar permissões: $e'));
    }
  }

  Future<void> _onStartAdvertising(
    StartAdvertisingEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    try {
      emit(ConnectionSearching());
      await _bluetoothService.startAdvertising('Valentine');
    } catch (e) {
      emit(ConnectionError('Erro ao iniciar divulgação: $e'));
    }
  }

  Future<void> _onStartDiscovery(
    StartDiscoveryEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    try {
      emit(ConnectionSearching());
      await _bluetoothService.startDiscovery('Valentine');
    } catch (e) {
      emit(ConnectionError('Erro ao iniciar descoberta: $e'));
    }
  }

  void _onConnectionStateChanged(
    ConnectionStateChangedEvent event,
    Emitter<ConnectionState> emit,
  ) {
    switch (event.state) {
      case BluetoothConnectionState.disconnected:
        emit(ConnectionDisconnected());
        break;
      case BluetoothConnectionState.advertising:
      case BluetoothConnectionState.discovering:
        emit(ConnectionSearching());
        break;
      case BluetoothConnectionState.connecting:
        emit(ConnectionConnecting());
        break;
      case BluetoothConnectionState.connected:
        emit(ConnectionConnected());
        break;
    }
  }

  Future<void> _onDisconnect(
    DisconnectEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    try {
      _bluetoothService.disconnect();
      emit(ConnectionDisconnected());
    } catch (e) {
      emit(ConnectionError('Erro ao desconectar: $e'));
    }
  }

  // -------------------------------------------------------------------------
  // Cleanup
  // -------------------------------------------------------------------------
  @override
  Future<void> close() {
    _connectionSub.cancel();
    return super.close();
  }
}
