import 'dart:async';
import 'package:flutter/material.dart';

class BackgroundSlideshow extends StatefulWidget {
  final Widget child; BackgroundSlideshow({required this.child});
  @override _BackgroundSlideshowState createState() => _BackgroundSlideshowState();
}
class _BackgroundSlideshowState extends State<BackgroundSlideshow> {
  final List<String> imgs=['assets/airplane.jpeg',
    'assets/hawamahal.jpeg','assets/kerala.jpeg','assets/mountains.jpeg','assets/taj.jpeg'];
  int idx=0;
  Timer? t;
  @override void initState(){ super.initState();
    t=Timer.periodic(Duration(seconds:5),(p){
    if(!mounted) return; setState(()=>idx=(idx+1)%imgs.length); }); }
  @override
  void dispose(){ t?.cancel();
    super.dispose(); }
  @override Widget build(BuildContext context){
    return Stack(
        children:[ AnimatedSwitcher(duration:Duration(milliseconds:800),
        child: Container(key:ValueKey(idx),
        decoration:
        BoxDecoration(
            image:DecorationImage(image:AssetImage(imgs[idx]), fit: BoxFit.cover)))),
      Container(
          color:Colors.white.withOpacity(0.35),
          child: widget.child) ]); }}
