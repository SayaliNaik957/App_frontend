import 'package:flutter/material.dart';
import 'package:separate_sih/utils/api_service.dart';

class AlertsPage extends StatefulWidget {
  @override
  _AlertsPageState createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  List<dynamic> alerts = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    try {
      final data = await ApiService.getAlerts();
      setState(() {
        alerts = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.indigo),
        title: Text('Alerts', style: TextStyle(color: Colors.indigo)),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Error: $error'))
              : alerts.isEmpty
                  ? Center(child: Text('No active alerts'))
                  : ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemBuilder: (c, i) {
                        final alert = alerts[i];
                        return Card(
                          child: ListTile(
                            leading: Icon(Icons.warning_rounded, color: Colors.orange),
                            title: Text(alert['title'] ?? 'Alert'),
                            subtitle: Text(alert['message'] ?? ''),
                            trailing: Text(
                              alert['type']?.toString().toUpperCase() ?? 'GENERAL',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (c, i) => SizedBox(height: 10),
                      itemCount: alerts.length,
                    ),
    );
  }
}
