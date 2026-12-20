import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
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

  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _statusUpdates = [];
  Timer? _refreshTimer;
  StreamSubscription<List<Map<String, dynamic>>>? _statusSubscription;

  @override
  void initState() {
    super.initState();
    if (_demoMode) {
      _statusUpdates = demoStatusUpdates.value;
      demoStatusUpdates.addListener(_syncDemoUpdates);
      return;
    }

    _isLoading = true;
    _fetchStatusUpdates();
    _setupRealtimeUpdates();
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        _fetchStatusUpdates(silent: true);
      }
    });
  }

  void _syncDemoUpdates() {
    if (!mounted) return;
    setState(() {
      _statusUpdates = demoStatusUpdates.value;
      _error = null;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _filterForUser(List<Map<String, dynamic>> data) {
    return data.where((update) => update['username'] == widget.username).toList();
  }

  Future<void> _fetchStatusUpdates({bool silent = false}) async {
    final supabase = Supabase.instance.client;

    if (!silent && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final data = await supabase
          .from('status_updates')
          .select()
          .eq('username', widget.username)
          .order('updated_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _statusUpdates = _filterForUser(List<Map<String, dynamic>>.from(data));
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Error fetching status updates: $error');
      if (!mounted) return;
      setState(() {
        _error = 'Status updates could not be loaded. Check the connection and retry.';
        _isLoading = false;
      });
    }
  }

  void _setupRealtimeUpdates() {
    final supabase = Supabase.instance.client;
    _statusSubscription?.cancel();

    _statusSubscription = supabase
        .from('status_updates')
        .stream(primaryKey: ['id'])
        .eq('username', widget.username)
        .order('updated_at', ascending: false)
        .listen(
          (data) {
            if (!mounted) return;
            setState(() {
              _statusUpdates = _filterForUser(data);
              _error = null;
              _isLoading = false;
            });
          },
          onError: (Object error) {
            debugPrint('Realtime status stream failed: $error');
          },
        );
  }

  void fetchStatusManually() {
    if (_demoMode) return;
    _fetchStatusUpdates();
  }

  Future<void> _confirmClearDemoTrail() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear demo trail?'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const Text(
            'This removes fuel, roadside and booking updates created in this demo browser session, including location details shown in those updates. Built-in sample updates stay. It does not delete server data or unrelated browser data.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep trail'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear trail'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    resetDemoStatusUpdates();
    messenger.showSnackBar(
      const SnackBar(content: Text('Demo request trail cleared')),
    );
  }

  Future<void> _logout() async {
    if (_demoMode) {
      resetDemoStatusUpdates();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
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

  String _formatTimestamp(dynamic raw) {
    final parsed = raw is DateTime ? raw : raw is String ? DateTime.tryParse(raw) : null;
    if (parsed == null) return 'time unavailable';
    return DateFormat('d MMM, h:mm a').format(parsed.toLocal());
  }

  @override
  void dispose() {
    demoStatusUpdates.removeListener(_syncDemoUpdates);
    _refreshTimer?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResqWorkflowShell(
        eyebrow: 'request status',
        title: 'Know what happened next.',
        subtitle:
            'Every submitted request should leave a visible, time-stamped trail here instead of forcing a support call.',
        icon: Icons.timeline,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: ResqColors.asphalt,
                  child: Text(
                    widget.username.isEmpty ? 'R' : widget.username[0].toUpperCase(),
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
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ResqColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        _demoMode ? 'explicit demo account' : 'signed-in account',
                        style: const TextStyle(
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
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: ResqColors.asphalt,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.support_agent, color: ResqColors.amber, size: 20),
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Latest request updates',
                    style: TextStyle(
                      color: ResqColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (!_demoMode)
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : fetchStatusManually,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Refresh'),
                  )
                else
                  TextButton.icon(
                    onPressed: _confirmClearDemoTrail,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 17,
                      color: ResqColors.rescue,
                    ),
                    label: const Text(
                      'Clear demo trail',
                      style: TextStyle(color: ResqColors.rescue),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_isLoading && _statusUpdates.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _statusUpdates.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4F0),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF0B8A8)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_outlined, color: ResqColors.rescue, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ResqColors.ink,
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: fetchStatusManually,
                      icon: const Icon(Icons.refresh, size: 17),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (_statusUpdates.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F1E7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2D6C5)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.inbox_outlined, color: ResqColors.muted, size: 30),
                    SizedBox(height: 8),
                    Text(
                      'No rescue updates yet.',
                      style: TextStyle(
                        color: ResqColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Submit fuel, roadside assistance or a service booking and the acknowledgment will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ResqColors.muted,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _statusUpdates.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final update = _statusUpdates[index];
                  final message = (update['status_message'] ?? update['message'] ?? 'Status update recorded').toString();
                  final status = (update['status'] ?? 'received').toString().replaceAll('_', ' ');
                  final serviceType = (update['service_type'] ?? 'request').toString();
                  return Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFE2D6C5)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x10000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: const BoxDecoration(
                            color: ResqColors.rescue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 5,
                                children: [
                                  _StatusPill(label: serviceType),
                                  _StatusPill(label: status, quiet: true),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                message,
                                style: const TextStyle(
                                  color: ResqColors.ink,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _formatTimestamp(update['updated_at']),
                                style: const TextStyle(
                                  color: ResqColors.muted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool quiet;

  const _StatusPill({required this.label, this.quiet = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: quiet ? const Color(0xFFF5EFE5) : const Color(0xFFFFEDE5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: quiet ? ResqColors.muted : ResqColors.rescue,
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
