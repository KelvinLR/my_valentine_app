import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/data/bluetooth_service.dart';

part 'connection_event.dart';
part 'connection_state.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  final BluetoothService _bluetoothService;

  late final StreamSubscription<BluetoothConnectionState> _connectionSub;

  ConnectionBloc({required BluetoothService bluetoothService})
    : _bluetoothService = bluetoothService,
      super(ConnectionInitial()) {
    on<CheckPermissionsEvent>(_onCheckPermissions);
    on<StartAdvertisingEvent>(_onStartAdvertising);
    on<StartDiscoveryEvent>(_onStartDiscovery);
    on<ConnectionStateChangedEvent>(_onConnectionStateChanged);
    on<DisconnectEvent>(_onDisconnect);

    _connectionSub = _bluetoothService.connectionStateStream.listen(
      (btState) => add(ConnectionStateChangedEvent(btState)),
    );
  }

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

  @override
  Future<void> close() {
    _connectionSub.cancel();
    return super.close();
  }
}
