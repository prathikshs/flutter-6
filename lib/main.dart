import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDUMMY_API_KEY",
      appId: "1:123456789:web:abcdef123456",
      messagingSenderId: "123456789",
      projectId: "educational-video-search",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Educational Video Search',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Educational Video Search'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _result = '';

  Future<void> _searchVideo() async {
    final String title = _searchController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _result = 'Please enter a video title.';
      });
      return;
    }

    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('videos')
          .where('title', isEqualTo: title)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final data = doc.data() as Map<String, dynamic>;
        final String videoTitle = data['title'] ?? 'Unknown';
        final String author = data['author'] ?? 'Unknown';
        final int copies = data['copies'] ?? 0;

        if (copies == 0) {
          _result = '$videoTitle – $author – Not Available – All Copies Issued';
        } else {
          _result = '$videoTitle – $author – $copies Copies Available';
        }
      } else {
        _result = 'Video not found';
      }
    } catch (e) {
      _result = 'Error searching video: $e';
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Enter Video Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _searchVideo,
              child: const Text('Search'),
            ),
            const SizedBox(height: 16),
            Text(
              _result,
              style: TextStyle(
                color: _result.contains('Not Available') ? Colors.red : Colors.black,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
