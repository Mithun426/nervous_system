import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nervous_system/services/raid_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RaidService _raidService = RaidService();
  final TextEditingController _chatController = TextEditingController();
  final List<String> _chatMessages = <String>[];
  
  Timer? _pulseTimer;
  Duration _timeUntilBoss = const Duration(hours: 1);
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _startGlobalPulse();
  }

  void _startGlobalPulse() {
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 100), (Timer timer) {
      if (!mounted) {
        return;
      }
      setState(() {
        final int newMillis = _timeUntilBoss.inMilliseconds - 100;
        if (newMillis <= 0) {
          _timeUntilBoss = Duration.zero;
          timer.cancel();
        } else {
          _timeUntilBoss = Duration(milliseconds: newMillis);
        }
      });
    });
  }

  Future<void> _joinRaid() async {
    if (_isJoining) {
      return;
    }
    
    setState(() {
      _isJoining = true;
    });

    try {
      final bool success = await _raidService.joinRaid();
      if (!mounted) {
        return;
      }
      
      setState(() {
        _isJoining = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully joined the raid!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Raid is full!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to join raid due to an error.')),
        );
      }
    }
  }

  void _sendMessage() {
    final String text = _chatController.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      _chatMessages.insert(0, text);
    });
    _chatController.clear();
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _chatController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    final String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    final String twoDigitMillis = twoDigits((duration.inMilliseconds.remainder(1000) ~/ 10));
    return '${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds.$twoDigitMillis';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('World Event: The Awakening'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 1. The Global Pulse
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        'Global Boss Spawns In:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDuration(_timeUntilBoss),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Colors.redAccent,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. The Geo-Raid
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        "Geo-Raid: Dragon's Lair",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Slots Filled: ${_raidService.currentSlots} / ${_raidService.maxSlots}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: (_isJoining || _raidService.currentSlots >= _raidService.maxSlots)
                            ? null
                            : () async {
                                await _joinRaid();
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        ),
                        child: _isJoining
                            ? const CircularProgressIndicator()
                            : const Text('Join Raid'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. The Engagement Chat
              const Text(
                'Engagement Chat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade800),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    reverse: true,
                    itemCount: _chatMessages.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person, size: 16),
                        ),
                        title: Text('Player_${_chatMessages.length - index}'),
                        subtitle: Text(_chatMessages[index]),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
