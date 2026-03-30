import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import 'widgets/alert_card_widget.dart';
import 'widgets/system_update_card_widget.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _lguAlerts = [
    {
      'id': 1,
      'title': 'Evacuation Center Open',
      'body':
          'Rizal High School Gymnasium is now open as an evacuation center for residents of Barangay Hagdan Bato.',
      'time': '10 mins ago',
      'type': 'evacuation',
      'isRead': false,
    },
    {
      'id': 2,
      'title': 'Typhoon Warning Signal No. 2',
      'body':
          'PAGASA has raised Typhoon Warning Signal No. 2 over Metro Manila. Residents are advised to stay indoors.',
      'time': '1 hour ago',
      'type': 'typhoon',
      'isRead': false,
    },
    {
      'id': 3,
      'title': 'Flood Advisory - Marikina River',
      'body':
          'Marikina River water level is at 18.5 meters. Residents in low-lying areas are advised to evacuate.',
      'time': '2 hours ago',
      'type': 'flood',
      'isRead': true,
    },
    {
      'id': 4,
      'title': 'Relief Operations',
      'body':
          'DSWD relief operations ongoing at Barangay Hall. Bring valid ID to claim relief goods.',
      'time': '3 hours ago',
      'type': 'relief',
      'isRead': true,
    },
  ];

  final List<Map<String, dynamic>> _systemUpdates = [
    {
      'id': 1,
      'title': 'Help is on the way!',
      'body':
          'Rescue Team Alpha has been dispatched to your reported location. ETA: 15 minutes.',
      'time': '5 mins ago',
      'status': 'dispatched',
      'isRead': false,
    },
    {
      'id': 2,
      'title': 'SOS Report Received',
      'body':
          'Your emergency report has been received and is being processed by the LGU response team.',
      'time': '20 mins ago',
      'status': 'received',
      'isRead': false,
    },
    {
      'id': 3,
      'title': 'Incident Resolved',
      'body':
          'Your previous incident report has been marked as resolved. Thank you for using BantayBayan.',
      'time': '2 days ago',
      'status': 'resolved',
      'isRead': true,
    },
    {
      'id': 4,
      'title': 'App Update Available',
      'body':
          'BantayBayan v2.1.0 is available with improved GPS accuracy and faster SOS response.',
      'time': '3 days ago',
      'status': 'info',
      'isRead': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final unreadLgu = _lguAlerts.where((a) => !(a['isRead'] as bool)).length;
    final unreadSystem = _systemUpdates
        .where((a) => !(a['isRead'] as bool))
        .length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notifications'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('LGU Alerts'),
                  if (unreadLgu > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryEmergency,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$unreadLgu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Updates'),
                  if (unreadSystem > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryAction,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$unreadSystem',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
          child: TabBarView(
            controller: _tabController,
            children: [
              ListView.separated(
                itemCount: _lguAlerts.length,
                separatorBuilder: (_, __) => SizedBox(height: 1.h),
                itemBuilder: (context, index) =>
                    AlertCardWidget(alert: _lguAlerts[index]),
              ),
              ListView.separated(
                itemCount: _systemUpdates.length,
                separatorBuilder: (_, __) => SizedBox(height: 1.h),
                itemBuilder: (context, index) =>
                    SystemUpdateCardWidget(update: _systemUpdates[index]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}