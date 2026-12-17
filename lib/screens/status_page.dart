import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // Add this import for date formatting
import 'dart:async';
import 'package:my_flutter_app/demo_mode.dart';
import '../theme.dart';
import 'workflow_shell.dart';

class StatusPage extends StatefulWidget {
  final String username;

  const StatusPage({super.key, required this.username});

  @override
  State<StatusPage> createState() => StatusPageState();
}

class StatusPageState extends State<StatusPage> {
  static const _demoMode = kResquatoDemoMode;

  final bool _isLoading = false;
  List<Map<String, dynamic>> _statusUpdates = [];
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    if (_demoMode) {
      _statusUpdates = demoStatusUpdates.value;
      demoStatusUpdates.addListener(_syncDemoUpdates);
      return;
    }
    _setupRealtimeUpdates();

    // Set up a periodic timer to refresh every 3 seconds
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _fetchStatusUpdates(); // Correctly reference the method to fetch updates
      } else {
        timer.cancel();
      }
    });
  }

  void _syncDemoUpdates() {
    if (!mounted) return;
    setState(() {
      _statusUpdates = demoStatusUpdates.value;
    });
  }

  Future<void> _fetchStatusUpdates() async {
    final supabase = Supabase.instance.client;

    try {
      final data = await supabase
          .from('status_updates')
          .select()
          .order('updated_at', ascending: false);

      setState(() {
        _statusUpdates =
            List<Map<String, dynamic>>.from(
              data,
            ).where((update) => update['username'] == widget.username).toList();
      });
    } catch (error) {
      debugPrint('Error fetching status updates: $error');
    }
  }

  void _setupRealtimeUpdates() {
    final supabase = Supabase.instance.client;

    supabase
        .from('status_updates')
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .listen((data) {
          setState(() {
            _statusUpdates = List<Map<String, dynamic>>.from(data);
          });
        });
  }

  void fetchStatusManually() {
    _setupRealtimeUpdates();
  }

  void _logout() async {
    if (_demoMode) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }
    try {
      await Supabase.instance.client.auth
          .signOut(); // Ensure sign-out is awaited
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false, // Remove all previous routes
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    demoStatusUpdates.removeListener(_syncDemoUpdates);
    // Cancel the timer when the widget is disposed
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 760;
    final timelineHeight =
        (MediaQuery.sizeOf(context).height - (wide ? 280 : 360))
            .clamp(250.0, 510.0)
            .toDouble();

    return Scaffold(
      body: ResqWorkflowShell(
        eyebrow: 'status trail',
        title: 'Every rescue update,\none visible timeline.',
        subtitle:
            'Follow the latest dispatch messages without calling support or refreshing the whole app.',
        icon: Icons.info,
        facts: const ['live updates', 'support line', 'account control'],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: ResqColors.asphalt,
                  child: Text(
                    widget.username.isEmpty
                        ? 'D'
                        : widget.username[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.username,
                        style: const TextStyle(
                          color: ResqColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'signed-in demo account',
                        style: TextStyle(
                          color: ResqColors.muted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text('logout'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: ResqColors.asphalt,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(Icons.support_agent, color: ResqColors.amber, size: 21),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Support line · 8973416296',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: timelineHeight,
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _statusUpdates.isEmpty
                      ? Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F1E7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2D6C5)),
                        ),
                        child: const Text(
                          'No rescue updates yet.',
                          style: TextStyle(
                            color: ResqColors.muted,
                            fontSize: 14,
                          ),
                        ),
                      )
                      : ListView.separated(
                        itemCount: _statusUpdates.length,
                        separatorBuilder:
                            (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final update = _statusUpdates[index];
                          final formattedDate = DateFormat(
                            'yyyy-MM-dd – kk:mm',
                          ).format(DateTime.parse(update['updated_at']));
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFE2D6C5),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x12000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 9,
                                      height: 9,
                                      decoration: const BoxDecoration(
                                        color: ResqColors.rescue,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        update['status_message'] ??
                                            'No message',
                                        style: const TextStyle(
                                          color: ResqColors.ink,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${update['username']} · $formattedDate',
                                  style: const TextStyle(
                                    color: ResqColors.muted,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
