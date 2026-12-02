import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';
import '../widgets/rsvp_button.dart';
import 'add_edit_event_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final String eventId;
  final String studentId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final service = EventService();

    return StreamBuilder<Event?>(
      stream: service.streamEvent(eventId),
      builder: (context, snapshot) {
        final event = snapshot.data;
        if (event == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        Future<void> _confirmDelete(BuildContext context, Event event) async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete event?'),
              content: Text('"${event.title}" will be permanently removed.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          if (ok == true) {
            await EventService().deleteEvent(event.id);
            if (context.mounted) Navigator.pop(context);
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Event Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditEventScreen(event: event),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _confirmDelete(context, event),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(label: Text(event.category)),
                const SizedBox(height: 12),
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18),
                    const SizedBox(width: 8),
                    Text(event.formattedDate),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 18),
                    const SizedBox(width: 8),
                    Text(event.location),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.people, size: 18),
                    const SizedBox(width: 8),
                    Text('${event.attendeeCount} attending'),
                  ],
                ),
                const SizedBox(height: 20),
                Text(event.description),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: RsvpButton(
                    isRsvped: event.isRsvpedBy(studentId),
                    onPressed: () => service.toggleRsvp(event, studentId),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
