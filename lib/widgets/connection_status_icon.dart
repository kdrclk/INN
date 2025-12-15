
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class ConnectionStatusIcon extends StatelessWidget {
  const ConnectionStatusIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('.info/connected').onValue,
      builder: (context, snapshot) {
        bool isConnected = false;
        if (snapshot.hasData && snapshot.data!.snapshot.value == true) {
          isConnected = true;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Tooltip(
            message: isConnected ? 'Sunucuya Bağlı' : 'Bağlantı Yok',
            child: Icon(
              isConnected ? Icons.link : Icons.link_off,
              color: isConnected ? Colors.green : Colors.red,
              size: 24,
            ),
          ),
        );
      },
    );
  }
}
