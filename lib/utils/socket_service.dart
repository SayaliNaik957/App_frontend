import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:async';

class SocketService {
  static late IO.Socket socket;
  static final _alertController = StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get alertStream => _alertController.stream;

  static void init(String touristId) {

    socket = IO.io('http://10.0.2.2:5000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      print('Connected to Socket.IO');
      socket.emit('join_room', touristId);
    });

    socket.on('new_alert', (data) {
      print('New Alert Received: $data');
      _alertController.add(Map<String, dynamic>.from(data));
    });

    socket.onDisconnect((_) => print('Disconnected from Socket.IO'));
  }

  static void dispose() {
    socket.dispose();
    _alertController.close();
  }
}
