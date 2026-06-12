import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

/// Represents the current state of the Bluetooth/Nearby connection.
enum BluetoothConnectionState {
  disconnected,
  advertising,
  discovering,
  connecting,
  connected,
}

/// Singleton service that wraps the `nearby_connections` package
/// to handle P2P Bluetooth communication between two phones.
class BluetoothService {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  static final BluetoothService _instance = BluetoothService._internal();

  factory BluetoothService() => _instance;

  BluetoothService._internal();

  // ---------------------------------------------------------------------------
  // Constants
  // ---------------------------------------------------------------------------
  static const String serviceId = 'com.kelvin.valentine';
  static const Strategy _strategy = Strategy.P2P_POINT_TO_POINT;

  // ---------------------------------------------------------------------------
  // Nearby instance
  // ---------------------------------------------------------------------------
  final Nearby _nearby = Nearby();

  // ---------------------------------------------------------------------------
  // Stream controllers
  // ---------------------------------------------------------------------------
  final StreamController<BluetoothConnectionState> _connectionStateController =
      StreamController<BluetoothConnectionState>.broadcast();

  final StreamController<bool> _loveReceivedController =
      StreamController<bool>.broadcast();

  // ---------------------------------------------------------------------------
  // Public streams
  // ---------------------------------------------------------------------------

  /// Emits connection state changes.
  Stream<BluetoothConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  /// Emits `true` whenever a 'LOVE' payload is received from the partner.
  Stream<bool> get loveReceivedStream => _loveReceivedController.stream;

  // ---------------------------------------------------------------------------
  // Connection state
  // ---------------------------------------------------------------------------
  String? _connectedEndpointId;

  /// The endpoint ID of the currently connected device, if any.
  String? get connectedEndpointId => _connectedEndpointId;

  /// Whether a peer device is currently connected.
  bool get isConnected => _connectedEndpointId != null;

  // ---------------------------------------------------------------------------
  // Permissions
  // ---------------------------------------------------------------------------

  /// Checks and requests the required permissions for Nearby Connections.
  /// Returns `true` when all permissions have been granted.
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

      // Consider permission granted if it is either `granted` or `limited`.
      final allGranted = statuses.values.every(
        (status) => status.isGranted || status.isLimited,
      );

      return allGranted;
    } catch (e) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Advertising
  // ---------------------------------------------------------------------------

  /// Starts advertising this device so that discoverers can find it.
  /// Connections are accepted automatically.
  Future<void> startAdvertising(String userName) async {
    try {
      _connectionStateController.add(BluetoothConnectionState.advertising);

      await _nearby.startAdvertising(
        userName,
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

  // ---------------------------------------------------------------------------
  // Discovery
  // ---------------------------------------------------------------------------

  /// Starts discovering nearby advertisers. When a device is found a
  /// connection request is sent automatically.
  Future<void> startDiscovery(String userName) async {
    try {
      _connectionStateController.add(BluetoothConnectionState.discovering);

      await _nearby.startDiscovery(
        userName,
        _strategy,
        serviceId: serviceId,
        onEndpointFound: (String endpointId, String endpointName, String serviceId) {
          _connectionStateController.add(BluetoothConnectionState.connecting);

          _nearby.requestConnection(
            userName,
            endpointId,
            onConnectionInitiated: _onConnectionInitiated,
            onConnectionResult: _onConnectionResult,
            onDisconnected: _onDisconnected,
          );
        },
        onEndpointLost: (String? endpointId) {
          // Endpoint lost before connecting — nothing to handle.
        },
      );
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  // ---------------------------------------------------------------------------
  // Sending payload
  // ---------------------------------------------------------------------------

  /// Sends a 'LOVE' payload to the connected endpoint.
  Future<void> sendLove() async {
    if (_connectedEndpointId == null) return;

    try {
      final bytes = Uint8List.fromList(utf8.encode('LOVE'));
      await _nearby.sendBytesPayload(_connectedEndpointId!, bytes);
    } catch (e) {
      // Fail silently — UI layer handles error via BLoC state.
    }
  }

  // ---------------------------------------------------------------------------
  // Disconnect
  // ---------------------------------------------------------------------------

  /// Disconnects from the current endpoint and stops advertising / discovery.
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

  // ---------------------------------------------------------------------------
  // Dispose
  // ---------------------------------------------------------------------------

  /// Cleans up stream controllers and disconnects.
  void dispose() {
    disconnect();
    _connectionStateController.close();
    _loveReceivedController.close();
  }

  // ---------------------------------------------------------------------------
  // Private callbacks
  // ---------------------------------------------------------------------------

  /// Called when a connection is initiated (by either advertising or discovery).
  /// Automatically accepts the connection and registers the payload listener.
  void _onConnectionInitiated(String endpointId, ConnectionInfo info) {
    _connectionStateController.add(BluetoothConnectionState.connecting);

    // Accept the connection automatically.
    _nearby.acceptConnection(
      endpointId,
      onPayLoadRecieved: (String endId, Payload payload) {
        // Check if the payload contains the 'LOVE' message.
        if (payload.type == PayloadType.BYTES && payload.bytes != null) {
          final message = utf8.decode(payload.bytes!);
          if (message == 'LOVE') {
            _loveReceivedController.add(true);
          }
        }
      },
    );
  }

  /// Called when the connection result is known.
  void _onConnectionResult(String endpointId, Status status) {
    if (status == Status.CONNECTED) {
      _connectedEndpointId = endpointId;
      _connectionStateController.add(BluetoothConnectionState.connected);

      // Stop advertising / discovery once connected.
      _nearby.stopAdvertising();
      _nearby.stopDiscovery();
    } else {
      _connectedEndpointId = null;
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  /// Called when the connected endpoint disconnects.
  void _onDisconnected(String endpointId) {
    _connectedEndpointId = null;
    _connectionStateController.add(BluetoothConnectionState.disconnected);
  }
}
