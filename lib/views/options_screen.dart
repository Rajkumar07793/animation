import 'package:animation/views/animation1.dart';
import 'package:animation/views/animation2.dart';
import 'package:animation/views/animation3.dart';
import 'package:flutter/material.dart';

class OptionsScreen extends StatelessWidget {
  const OptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animation Gallery'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOption(
            context,
            'Animation 1: 3D Menu',
            'Staggered menu with particle network',
            const AnimationScreen(),
          ),
          const SizedBox(height: 16),
          _buildOption(
            context,
            'Animation 2: Quantum Flux',
            'Interactive 3D gyroscopic simulation (Tap & Drag)',
            const Animation2Screen(),
          ),
          const SizedBox(height: 16),
          _buildOption(
            context,
            'Animation 3: Solar System',
            'Orbiting planets with galaxy background (Pinch to Zoom)',
            const Animation3Screen(),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
      BuildContext context, String title, String subtitle, Widget screen) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.animation)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
      ),
    );
  }
}
