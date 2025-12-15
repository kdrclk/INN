import 'package:firebase_database/firebase_database.dart';
import 'package:myapp/models/sistem_log_model.dart';
import 'package:myapp/models/cihaz_model.dart';
import 'package:myapp/models/node_model.dart';

import 'package:rxdart/rxdart.dart';

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // App Connection Stream
  Stream<bool> get connectionStream => _db.child('.info/connected').onValue.map((event) {
    return event.snapshot.value == true;
  });

  // Cihazları dinle (Offline Mode Destekli)
  Stream<List<Cihaz>> get cihazlarStream {

    return Rx.combineLatest2(
      _db.child('cihazlar_anlik').onValue,
      connectionStream,
      (DatabaseEvent deviceEvent, bool isConnected) {
        final data = deviceEvent.snapshot.value;
        if (data == null) return <Cihaz>[];
        
        final Map<dynamic, dynamic> map = data as Map<dynamic, dynamic>;
        
        return map.entries.map((e) {
          final rawMap = Map<String, dynamic>.from(e.value as Map);
          
          // Force Offline if App is disconnected
          if (!isConnected) {
            rawMap['is_online'] = false;
            rawMap['durum'] = 'OFFLINE (Baglanti Yok)';
          }
          
          return Cihaz.fromMap(e.key, rawMap);
        }).toList();
      }
    );
  }

  // NEW: Node Management Stream
  Stream<List<SystemNode>> get nodesStream => _db.child('sistem_nodelari').onValue.map((event) {
    final List<SystemNode> nodes = [];
    if (event.snapshot.value != null) {
      final map = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      map.forEach((key, value) {
        nodes.add(SystemNode.fromMap(key, Map<String, dynamic>.from(value)));
      });
    }
    return nodes;
  });

  // NEW: Add Node
  Future<void> addNode(SystemNode node) async {
      await _db.child('sistem_nodelari/${node.id}').set(node.toMap());
  }

  // NEW: Delete Node
  Future<void> deleteNode(String nodeId) async {
      await _db.child('sistem_nodelari/$nodeId').remove();
  }


  // Logları dinle
  Stream<List<SistemLog>> get loglarStream {
    return _db.child('sistem_loglari').orderByChild('timestamp').limitToLast(100).onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return [];

      final Map<dynamic, dynamic> map = data as Map<dynamic, dynamic>;
      final List<SistemLog> logs = map.entries.map((e) => SistemLog.fromMap(e.key, Map<dynamic, dynamic>.from(e.value))).toList();
      
      // Tarihe göre tersten sırala (en yeni en üstte)
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return logs;
    });
  }

  // Komut gönder
  Future<void> komutGonder(String cihazId, String komut, String userId) async {
    final newCmdRef = _db.child('cihaz_komutlari').child(cihazId).push();
    await newCmdRef.set({
      'komut_id': newCmdRef.key,
      'aksiyon': komut,
      'gonderen_uid': userId,
      'timestamp': ServerValue.timestamp,
      'durum': 'BEKLIYOR',
    });
  }

  // Cihaz Sil (Node'dan ve DB'den)
  Future<void> deleteDevice(Cihaz device) async {
    if (device.nodeId.isNotEmpty) {
      // Find parent (usually the device itself if it's a Node, or its parent)
      // Actually command should go to parentNodeId
      // Ensure parentNodeId is valid.
      String targetNode = device.parentNodeId.isNotEmpty ? device.parentNodeId : device.nodeId;
      
      final cmdRef = _db.child('cihaz_komutlari').child(targetNode).push();
      // Format: Explicit fields for Bridge
      await cmdRef.set({
        'komut_id': cmdRef.key,
        'aksiyon': 'CONFIG', 
        'cmd': 'config',
        'channel': device.configChannel,
        'type': 0, // 0 = DELETE in Firmware
        'pin': 0,
        'pin_mode': 0,
        'interval': 0,
        'gonderen_uid': 'app_user',
        'timestamp': ServerValue.timestamp,
        'durum': 'BEKLIYOR',
      });
      
      // Node'un işlemesi için kısa bir süre bekle
      await Future.delayed(const Duration(seconds: 2));
    }
    
    // 2. DB'den Sil
    await _db.child('cihazlar_anlik').child(device.id).remove();
  }
}
