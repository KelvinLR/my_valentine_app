import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

enum BluetoothConnectionState {
  disconnected,
  advertising,
  discovering,
  connecting,
  connected,
}

class BluetoothService {
  static final BluetoothService _instance = BluetoothService._internal();

  factory BluetoothService() => _instance;

  BluetoothService._internal();

  static const String serviceId = 'com.kelvin.valentine';
  static const Strategy _strategy = Strategy.P2P_STAR;

  final Nearby _nearby = Nearby();

  final int _localId = Random().nextInt(1000000);

  final StreamController<BluetoothConnectionState> _connectionStateController =
      StreamController<BluetoothConnectionState>.broadcast();

  final StreamController<bool> _loveReceivedController =
      StreamController<bool>.broadcast();

  Stream<BluetoothConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  Stream<bool> get loveReceivedStream => _loveReceivedController.stream;

  String? _connectedEndpointId;

  String? get connectedEndpointId => _connectedEndpointId;

  bool get isConnected => _connectedEndpointId != null;

  Future<bool> checkPermissions() async {
    try {
      final permissions = <Permission>[
        Permission.bluetooth,
        Permission.bluetoothAdvertise,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.location,
        Permission.nearbyWifiDevices,
      ];

      final statuses = await permissions.request();

      final allGranted = statuses.values.every(
        (status) => status.isGranted || status.isLimited,
      );

      return allGranted;
    } catch (e) {
      return false;
    }
  }

  Future<void> startAdvertising(String userName) async {
    try {
      final uniqueName = '${userName}_$_localId';
      _connectionStateController.add(BluetoothConnectionState.advertising);

      await _nearby.startAdvertising(
        uniqueName,
        _strategy,
        serviceId: serviceId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  Future<void> startDiscovery(String userName) async {
    try {
      final uniqueName = '${userName}_$_localId';
      _connectionStateController.add(BluetoothConnectionState.discovering);

      await _nearby.startDiscovery(
        uniqueName,
        _strategy,
        serviceId: serviceId,
        onEndpointFound:
            (String endpointId, String endpointName, String svcId) async {
              try {
                final parts = endpointName.split('_');
                if (parts.length >= 2) {
                  final remoteId = int.parse(parts.last);

                  if (_localId < remoteId) {
                    _nearby.stopDiscovery();
                    _connectionStateController.add(
                      BluetoothConnectionState.connecting,
                    );

                    await _nearby.requestConnection(
                      uniqueName,
                      endpointId,
                      onConnectionInitiated: _onConnectionInitiated,
                      onConnectionResult: _onConnectionResult,
                      onDisconnected: _onDisconnected,
                    );
                  } else {
                    // We have the larger ID. Do nothing and wait for the remote device
                    // (which has the smaller ID) to request the connection.
                  }
                }
              } catch (e) {
                // Fallback if parsing fails or any other error occurs
              }
            },
        onEndpointLost: (String? endpointId) {
          // Endpoint lost before connecting — nothing to handle.
        },
      );
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  Future<void> sendLove() async {
    if (_connectedEndpointId == null) return;

    try {
      final bytes = Uint8List.fromList(utf8.encode('LOVE'));
      await _nearby.sendBytesPayload(_connectedEndpointId!, bytes);
    } catch (e) {
      // todo: raise error
    }
  }

  void disconnect() {
    try {
      if (_connectedEndpointId != null) {
        _nearby.disconnectFromEndpoint(_connectedEndpointId!);
      }
      _nearby.stopAdvertising();
      _nearby.stopDiscovery();
      _connectedEndpointId = null;
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    } catch (e) {
      _connectedEndpointId = null;
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  void dispose() {
    disconnect();
    _connectionStateController.close();
    _loveReceivedController.close();
  }

  void _onConnectionInitiated(String endpointId, ConnectionInfo info) {
    _connectionStateController.add(BluetoothConnectionState.connecting);

    _nearby.acceptConnection(
      endpointId,
      onPayLoadRecieved: (String endId, Payload payload) {
        if (payload.type == PayloadType.BYTES && payload.bytes != null) {
          final message = utf8.decode(payload.bytes!);
          if (message == 'LOVE') {
            _loveReceivedController.add(true);
          }
        }
      },
    );
  }

  void _onConnectionResult(String endpointId, Status status) {
    if (status == Status.CONNECTED) {
      _connectedEndpointId = endpointId;
      _connectionStateController.add(BluetoothConnectionState.connected);

      _nearby.stopAdvertising();
      _nearby.stopDiscovery();
    } else {
      _connectedEndpointId = null;
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  void _onDisconnected(String endpointId) {
    _connectedEndpointId = null;
    _connectionStateController.add(BluetoothConnectionState.disconnected);
  }
}
