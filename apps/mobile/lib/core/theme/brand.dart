import 'package:flutter/material.dart';

/// SmartRide brand colours for illustrated surfaces (hero banners, menu header, opening screen).
/// They are the FDR-0002 token colours: rider teal, a deeper teal for depth, and mint.
abstract final class Brand {
  static const teal = Color(0xFF07546A);
  static const deep = Color(0xFF032E3B);
  static const mint = Color(0xFF34D399);
  static const ink = Color(0xFF04130D);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A6A84), teal, deep],
    stops: [0, 0.45, 1],
  );
}
