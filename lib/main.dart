import 'package:flutter/material.dart';
import 'screen/page_one.dart';
import 'screen/page_two.dart';
import 'screen/page_three.dart';
import 'screen/page_four.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FSL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.lightBlue),
      home: _isLoading ? const LoadingScreen() : const HomePage(),
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.lightBlue,
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ButtonStyle darkButtonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.lightBlue, // <-- fixed here
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      textStyle: const TextStyle(fontSize: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filipino Sign Language'),
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/image_bg/bg_app.png', // make sure your image path is correct
            fit: BoxFit.cover,
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var item in _buildButtons(context, darkButtonStyle)) ...[
                  SizedBox(width: 200, height: 60, child: item),
                  const SizedBox(height: 15),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildButtons(BuildContext context, ButtonStyle style) {
    return [
      ElevatedButton(
        style: style,
        child: const Text('Alpabeto'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PageOne()),
          );
        },
      ),
      ElevatedButton(
        style: style,
        child: const Text('Mga Salita'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PageTwo()),
          );
        },
      ),
      ElevatedButton(
        style: style,
        child: const Text('Mga Pangungusap'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PageThree()),
          );
        },
      ),
      ElevatedButton(
        style: style,
        child: const Text('Tagasalin'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PageFour()),
          );
        },
      ),
    ];
  }
}
