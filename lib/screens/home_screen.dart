import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';
import 'add_edit_event_screen.dart';
import 'event_detail_screen.dart';
import 'events_screen.dart';
import 'my_events_screen.dart';

class HomeScreen extends StatefulWidget {
  final String studentId;
  const HomeScreen({super.key, required this.studentId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = EventService();
  int _currentIndex = 0;

  bool _seeding = false;

  Future<void> _seed() async {
    if (_seeding) return;
    setState(() => _seeding = true);
    try {
      await _service.seedDummyEvents();
    } catch (e) {
      if (!mounted) return;
      setState(() => _seeding = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load events: $e')));
    }
  }

  void _toggleRsvp(Event event) => _service.toggleRsvp(event, widget.studentId);

  void _openEvent(Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EventDetailScreen(eventId: event.id, studentId: widget.studentId),
      ),
    );
  }

  void _openAddEvent() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditEventScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'School Events' : 'My Events'),
      ),
      body: StreamBuilder<List<Event>>(
        stream: _service.streamEvents(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = snapshot.data!;
          if (events.isEmpty) {
            return Center(
              child: FilledButton(
                onPressed: _seeding ? null : _seed,
                child: Text(_seeding ? 'Loading...' : 'Load sample events'),
              ),
            );
          }
          final screens = [
            EventsScreen(
              events: events,
              studentId: widget.studentId,
              onToggleRsvp: _toggleRsvp,
              onOpenEvent: _openEvent,
            ),
            MyEventsScreen(
              events: events,
              studentId: widget.studentId,
              onToggleRsvp: _toggleRsvp,
              onOpenEvent: _openEvent,
            ),
          ];
          return screens[_currentIndex];
        },
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: _openAddEvent,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'My Events'),
        ],
      ),
    );
  }
}
