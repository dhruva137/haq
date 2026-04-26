import 'dart:async';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';

enum GeminiLiveStatus { connecting, connected, listening, processing, done, error }

class GeminiLiveService {
  WebSocketChannel? _channel;
  final StreamController<String> _transcriptController = StreamController.broadcast();
  final StreamController<GeminiLiveStatus> _statusController = StreamController.broadcast();

  Stream<String> get transcript => _transcriptController.stream;
  Stream<GeminiLiveStatus> get status => _statusController.stream;

  Future<void> connect({required String language, required String platformHint}) async {
    _statusController.add(GeminiLiveStatus.connecting);
    // Real implementation would connect to the backend proxy
    final uri = Uri.parse("ws://localhost:8080/api/v1/ws/voice-intake?language=$language");
    _channel = WebSocketChannel.connect(uri);
    _statusController.add(GeminiLiveStatus.connected);
    
    _channel!.stream.listen((message) {
      // Handle server messages
      _transcriptController.add(message.toString());
    });
  }

  Future<void> sendAudioChunk(Uint8List audioData) async {
    _channel?.sink.add(audioData);
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _statusController.add(GeminiLiveStatus.done);
  }
}
