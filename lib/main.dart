import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';


const double latitude = 35.1856; // Nicosia, Cyprus Values
const double longitude = 33.3823;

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

Future<DateTime> fetchSunset() async {
  final url = Uri.parse(
    'https://api.sunrise-sunset.org/json?lat=$latitude&lng=$longitude&formatted=0',
  );
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw Exception('Request failed: ${response.statusCode}');
  }

  final data = jsonDecode(response.body);

  return DateTime.parse(data['results']['sunset']).toLocal();
}

String formatTime(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

const walkCueMinutes = 30;

String timeUntil(DateTime walkCue) {
  final left = walkCue.difference(DateTime.now());
  if (left.isNegative) {
    return 'Time for your walk';
  }
  final hours = left.inHours;
  final minutes = left.inMinutes % 60;
  return 'Starts in $hours h $minutes min';
}
const Set<int> walkedDays = {};
int currentStreak() {
  var day = DateTime.now().weekday;
  if (!walkedDays.contains(day)) {
    day--;
  }
  var streak = 0;
  while (day >= 1 && walkedDays.contains(day)) {
    streak++;
    day--;
  }
  return streak;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<DateTime> sunset;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    sunset = fetchSunset();
    timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: FutureBuilder<DateTime>(
          future: sunset,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not load the sunset time');
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final sunsetTime = snapshot.data!;
            final walkCue = sunsetTime.subtract(
              const Duration(minutes: walkCueMinutes),
            );

            return Column(
              crossAxisAlignment: .stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text('Sunset'),
                      Text(
                        formatTime(sunsetTime),
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      Text('Walk cue at ${formatTime(walkCue)}'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(timeUntil(walkCue), textAlign: .center),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black87,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WalkScreen(),
                      ),
                    );
                  },
                  child: const Text('Start walk'),
                ),
                const SizedBox(height: 32),
                Text(
                  'Streak: ${currentStreak()} evenings',
                  style: const TextStyle(fontWeight: .bold),
                ),
                const SizedBox(height: 12),
                const WeekDots(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class WeekDots extends StatelessWidget {
  const WeekDots({super.key});

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final today = DateTime.now().weekday;

    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        for (var day = 1; day <= 7; day++)
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: .circle,
                  color: walkedDays.contains(day)
                      ? Colors.blue.shade100
                      : Colors.white,
                  border: Border.all(
                    color: day > today ? Colors.grey.shade300 : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(letters[day - 1]),
            ],
          ),
      ],
    );
  }
}

class WalkScreen extends StatelessWidget {
  const WalkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Walk')),
      body: const Center(child: Text('Your walk has started')),
    );
  }
}