
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/sistem_log_model.dart';

class LogTab extends StatefulWidget {
  const LogTab({super.key});

  @override
  State<LogTab> createState() => _LogTabState();
}

class _LogTabState extends State<LogTab> {
  // Sahte log verileri
  final List<SistemLog> _allLogs = [
    SistemLog(id: '1', mesaj: 'Sistem başarıyla başlatıldı.', zaman: DateTime.now().subtract(const Duration(minutes: 2)), seviye: LogSeviyesi.success),
    SistemLog(id: '2', mesaj: 'cihaz_001 bağlandı.', zaman: DateTime.now().subtract(const Duration(minutes: 1)), seviye: LogSeviyesi.info, cihazId: 'cihaz_001'),
    SistemLog(id: '3', mesaj: 'cihaz_002 için sinyal gücü zayıf.', zaman: DateTime.now().subtract(const Duration(seconds: 45)), seviye: LogSeviyesi.warning, cihazId: 'cihaz_002'),
    SistemLog(id: '4', mesaj: 'cihaz_003 veri gönderemedi.', zaman: DateTime.now().subtract(const Duration(seconds: 30)), seviye: LogSeviyesi.error, cihazId: 'cihaz_003'),
    SistemLog(id: '5', mesaj: 'Veritabanı bağlantısı kuruldu.', zaman: DateTime.now().subtract(const Duration(seconds: 10)), seviye: LogSeviyesi.info),
    SistemLog(id: '6', mesaj: 'cihaz_001 için yeni komut alındı: BAŞLAT.', zaman: DateTime.now(), seviye: LogSeviyesi.success, cihazId: 'cihaz_001'),
  ];

  final Set<LogSeviyesi> _selectedFilters = {};

  List<SistemLog> get _filteredLogs {
    if (_selectedFilters.isEmpty) {
      return _allLogs;
    }
    return _allLogs.where((log) => _selectedFilters.contains(log.seviye)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: _filteredLogs.length,
            itemBuilder: (context, index) {
              final log = _filteredLogs[index];
              return _buildLogTile(log);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Wrap(
        spacing: 8.0,
        children: LogSeviyesi.values.map((seviye) {
          return FilterChip(
            label: Text(seviye.name),
            selected: _selectedFilters.contains(seviye),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedFilters.add(seviye);
                } else {
                  _selectedFilters.remove(seviye);
                }
              });
            },
            avatar: Icon(SistemLog(id: '', mesaj: '', zaman: DateTime.now(), seviye: seviye).ikon, size: 18),
            selectedColor: SistemLog(id: '', mesaj: '', zaman: DateTime.now(), seviye: seviye).renk.withOpacity(0.3),
            showCheckmark: false,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogTile(SistemLog log) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('HH:mm:ss');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: log.renk.withOpacity(0.7), width: 1),
      ),
      child: ListTile(
        leading: Icon(log.ikon, color: log.renk, size: 30),
        title: Text(log.mesaj, style: theme.textTheme.bodyLarge),
        subtitle: Text(
          '${log.cihazId != null ? '${log.cihazId} - ' : ''}${timeFormat.format(log.zaman)}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Icon(Icons.chevron_right, color: theme.unselectedWidgetColor),
        onTap: () {
          // İleride log detayları gösterilebilir
        },
      ),
    );
  }
}
