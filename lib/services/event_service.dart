import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dummy_events.dart';
import '../models/event.dart';

const String _baseUrl =
    
'https://capstone-belangel-default-rtdb.asia-southeast1.firebasedatabase.app';

class EventService {
  Uri _uri(String path) => Uri.parse('$_baseUrl/$path.json');

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Request failed (${res.statusCode}): ${res.body}');
    }
  }

  
  Future<List<Event>> fetchEvents() async {
    final res = await http.get(_uri('events'));
    _check(res);
    final data = jsonDecode(res.body);
    if (data == null) return [];
    final map = Map<String, dynamic>.from(data as Map);
    final events = map.entries
        .map((e) => Event.fromMap(
            e.key, Map<dynamic, dynamic>.from(e.value as Map)))
        .toList();
    events.sort((a, b) => a.date.compareTo(b.date));
    return events;
  }

  Future<Event?> fetchEvent(String id) async {
    final res = await http.get(_uri('events/$id'));
    _check(res);
    final data = jsonDecode(res.body);
    if (data == null) return null;
    return Event.fromMap(id, Map<dynamic, dynamic>.from(data as Map));
  }

  
  Stream<List<Event>> streamEvents() async* {
    while (true) {
      yield await fetchEvents();
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  Stream<Event?> streamEvent(String id) async* {
    while (true) {
      yield await fetchEvent(id);
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  
  Future<void> addEvent(Event event) async {
    final res = await http.post(_uri('events'), body: jsonEncode(event.toMap()));
    _check(res);
  }

  
  Future<void> updateEvent(Event event) async {
    final res = await http.patch(_uri('events/${event.id}'),
        body: jsonEncode(event.toMap()));
    _check(res);
  }

  Future<void> toggleRsvp(Event event, String studentId) async {
    final uri = _uri('events/${event.id}/attendees/$studentId');
    final res = event.isRsvpedBy(studentId)
        ? await http.delete(uri)
        : await http.put(uri, body: 'true');
    _check(res);
  }

  
  Future<void> deleteEvent(String id) async {
    final res = await http.delete(_uri('events/$id'));
    _check(res);
  }

  Future<void> seedDummyEvents() async {
  
  if ((await fetchEvents()).isNotEmpty) return;
  for (final e in dummyEvents) {
    await addEvent(e);
  }
}
}