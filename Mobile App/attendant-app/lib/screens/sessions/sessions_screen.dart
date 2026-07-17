import 'package:flutter/material.dart';
import 'all_sessions_view.dart';
import 'pending_requests_screen.dart';

/// Top-level "Sessions" tab of the bottom navigation. Hosts two tabs:
/// Pending (approve/reject incoming requests) and All Sessions (full
/// history with status filters and search).
class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sessions'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'All Sessions'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PendingRequestsView(),
            AllSessionsView(),
          ],
        ),
      ),
    );
  }
}
