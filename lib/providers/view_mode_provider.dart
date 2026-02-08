import 'package:flutter_riverpod/flutter_riverpod.dart';

/// true = vue carte, false = vue liste
final isMapViewProvider = StateProvider<bool>((ref) => true);
