String formatEventDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${months[date.month - 1]} ${date.day}, ${date.year} • $hour:$minute $period';
}

class Event {
  final String id;
  final String title;
  final String description;
  final String location;
  final String category;
  final DateTime date;
  final List<String> attendees;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.date,
    this.attendees = const [],
  });

  int get attendeeCount => attendees.length;
  String get formattedDate => formatEventDate(date);
  bool isRsvpedBy(String studentId) => attendees.contains(studentId);

  factory Event.fromMap(String id, Map<dynamic, dynamic> data) {
   
    final attendeesMap = data['attendees'] as Map<dynamic, dynamic>? ?? {};
    return Event(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      category: data['category'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(data['date'] as int),
      attendees: attendeesMap.keys.map((k) => k.toString()).toList(),
    );
  }

 
  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'location': location,
        'category': category,
        'date': date.millisecondsSinceEpoch,
      };
}