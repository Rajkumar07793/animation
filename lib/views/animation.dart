import 'package:flutter/material.dart';

class Animation1Screen extends StatefulWidget {
  const Animation1Screen({super.key});

  @override
  State<Animation1Screen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<Animation1Screen>
    with SingleTickerProviderStateMixin {
  Animation<double>? animation;
  AnimationController? controller;

  Animation<Color?>? colorAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    animation = Tween<double>(begin: 100, end: 200).animate(controller!);
    colorAnimation =
        ColorTween(begin: Colors.red, end: Colors.blue).animate(controller!);
    controller!.forward();
    controller!.addListener(() {
      print(animation?.value);
      print(controller!.status);
      controller!.status == AnimationStatus.completed
          ? controller!.reverse()
          : null;
      setState(() {});
      if (controller!.status == AnimationStatus.dismissed) {
        controller!.forward();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    controller!.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RotationTransition(
        turns: Tween(begin: 0.0, end: 1.0).animate(controller!),
        child: Container(
            width: animation?.value,
            height: animation?.value,
            color: colorAnimation?.value),
      ),
    );
  }
}
