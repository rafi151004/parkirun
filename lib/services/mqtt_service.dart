import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart'; // KHUSUS MOBILE (TCP)

class MqttService with ChangeNotifier {
  // Gunakan Hostname saja (Tanpa wss://)
  final String _broker = '04d5d25a625b45359541289c12a2bdde.s1.eu.hivemq.cloud';
  
  // Port 8883 adalah standar SSL untuk Mobile (Non-WebSocket)
  final int _port = 8883; 
  
  final String _username = 'smartparking'; 
  final String _password = 'Smartparking1'; 
  final String _topicSlot = 'parkir/slot';
  final String _topicGate = 'parkir/gate';

  // Client ID unik
  final String _clientId = 'mobile_client_${DateTime.now().millisecondsSinceEpoch % 100000}';

  // Tipe data spesifik ServerClient
  MqttServerClient? _client; 
  
  String _currentStatus = "Disconnected";
  final List<String> _messages = [];

  final _slotDataController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get slotStream => _slotDataController.stream;

  String get status => _currentStatus;
  List<String> get messages => _messages;

  Future<void> connect() async {
    // --- KONFIGURASI KHUSUS MOBILE (TCP/SSL) ---
    _client = MqttServerClient(_broker, _clientId);
    _client!.port = _port;
    
    // Wajib True untuk HiveMQ Cloud
    _client!.secure = true; 
    
    // PENTING: Matikan WebSocket agar murni pakai TCP
    _client!.useWebSocket = false; 
    
    _client!.keepAlivePeriod = 20;
    _client!.logging(on: true);

    // Setup Callback
    _setupListeners();

    final connMess = MqttConnectMessage()
        .withClientIdentifier(_clientId)
        .withWillTopic('willtopic')
        .withWillMessage('Client Offline')
        .authenticateAs(_username, _password)
        .startClean() // Session baru setiap konek
        .withWillQos(MqttQos.atLeastOnce);

    _client!.connectionMessage = connMess;

    try {
      debugPrint('--- MQTT DEBUG: Menghubungkan ke HiveMQ Cloud (Mobile TCP)... ---');
      _updateStatus("Connecting...");
      await _client!.connect();
    } catch (e) {
      debugPrint('--- MQTT DEBUG ERROR: $e ---');
      _updateStatus("Connection failed");
      _client!.disconnect();
    }

    // Listener Pesan Masuk
    if (_client!.updates != null) {
      _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
        final recMess = c![0].payload as MqttPublishMessage;
        final pt = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        final topic = c[0].topic;

        if (topic == _topicSlot) {
          try {
            final Map<String, dynamic> data = jsonDecode(pt);
            _slotDataController.add(data);
          } catch (e) {
            // Fallback jika format bukan JSON sempurna
            _slotDataController.add({"count": pt});
          }
        }

        _messages.add(pt);
        notifyListeners();
        debugPrint('RECEIVED: topic="$topic", payload="$pt"');
      });
    }
  }

  void publish(String topic, String message) {
    if (_client?.connectionStatus?.state == MqttConnectionState.connected) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(message);
      _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
      debugPrint('PUBLISHED: $topic -> $message');
    }
  }

  void disconnect() {
    _client?.disconnect();
  }

  void _setupListeners() {
    _client!.onConnected = _onConnected;
    _client!.onDisconnected = _onDisconnected;
    _client!.onSubscribed = _onSubscribed;
    _client!.pongCallback = () => debugPrint('MQTT PONG received');
  }

  void _updateStatus(String status) {
    _currentStatus = status;
    notifyListeners();
    debugPrint('MQTT STATUS: $_currentStatus');
  }

  void _onConnected() {
    _updateStatus("Connected");
    // Subscribe topik setelah terhubung
    _client!.subscribe(_topicSlot, MqttQos.atLeastOnce);
    _client!.subscribe(_topicGate, MqttQos.atLeastOnce);
  }

  void _onDisconnected() {
    _updateStatus("Disconnected");
    debugPrint('MQTT DEBUG: Client Terputus');
  }

  void _onSubscribed(String topic) {
    debugPrint('MQTT DEBUG: Subscribed to $topic');
  }
}