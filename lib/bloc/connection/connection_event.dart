part of 'connection_bloc.dart';

abstract class ConnectionEvent {}

class StartAdvertisingEvent extends ConnectionEvent {}

class StartDiscoveryEvent extends ConnectionEvent {}

class ConnectionStateChangedEvent extends ConnectionEvent {
  final BluetoothConnectionState state;
  ConnectionStateChangedEvent(this.state);
}

class DisconnectEvent extends ConnectionEvent {}

class CheckPermissionsEvent extends ConnectionEvent {}
