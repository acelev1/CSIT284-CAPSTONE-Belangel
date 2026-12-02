import 'package:flutter/material.dart';
import 'home_screen.dart';

class StudentIdScreen extends StatefulWidget {
  const StudentIdScreen({super.key});

  @override
  State<StudentIdScreen> createState() => _StudentIdScreenState();
}

class _StudentIdScreenState extends State<StudentIdScreen> {
  final _controller = TextEditingController();
  String? _error;

  void _continue() {
    final id = _controller.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Please enter your student ID');
      return;
    }
    
    if (RegExp(r'[.$#\[\]/\s]').hasMatch(id)) {
      setState(() => _error = 'ID cannot contain spaces or . \$ # [ ] /');
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(studentId: id)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_available, size: 80),
            const SizedBox(height: 16),
            Text('School Event RSVP',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 32),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Student ID',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
              onSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _continue,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}