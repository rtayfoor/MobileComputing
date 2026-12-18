import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';


const double latitude = 30.0444; // nicosia, cyprus
const double longitude = 31.2357;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sunset',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.orange)),
      home: const HomeScreen(),
    );
  }
}

// Asks the free sunrise-sunset.org API for today's sunset time.
Future<String> fetchSunset() async {
  final url = Uri.parse(
    'https://api.sunrise-sunset.org/json?lat=$latitude&lng=$longitude&formatted=0',
  );
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw Exception('Request failed: ${response.statusCode}');
  }

  final data = jsonDecode(response.body);
  // The API gives the time in UTC, so convert it to the phone's time zone.
  final sunset = DateTime.parse(data['results']['sunset']).toLocal();
  final hour = sunset.hour.toString().padLeft(2, '0');
  final minute = sunset.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<String> sunset;

  @override
  void initState() {
    super.initState();
    sunset = fetchSunset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: FutureBuilder<String>(
          future: sunset,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Column(
                mainAxisAlignment: .center,
                children: [
                  const Text('Sunset today'),
                  Text(
                    snapshot.data!,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                ],
              );
            }
            if (snapshot.hasError) {
              return const Text('Could not load the sunset time');
            }
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}