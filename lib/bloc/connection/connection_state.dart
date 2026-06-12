part of 'connection_bloc.dart';

abstract class ConnectionState {}

class ConnectionInitial extends ConnectionState {}

class ConnectionPermissionDenied extends ConnectionState {}

class ConnectionSearching extends ConnectionState {}

class ConnectionConnecting extends ConnectionState {}

class ConnectionConnected extends ConnectionState {}

class ConnectionDisconnected extends ConnectionState {}

class ConnectionError extends ConnectionState {
  final String message;
  ConnectionError(this.message);
}
