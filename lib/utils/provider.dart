import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeTabControllerProvider = Provider<PageController>((ref) {
  return PageController(initialPage: 0);
});

final currentTabIndexProvider = StateProvider<int>((ref) => 0);

// Nav-bars Providers
final navItem1ScrollToTopProvider = StateProvider<bool>((ref) => false);
final navItem2ScrollToTopProvider = StateProvider<bool>((ref) => false);
final navItem3ScrollToTopProvider = StateProvider<bool>((ref) => false);
final navItem4ScrollToTopProvider = StateProvider<bool>((ref) => false);
final navItem5ScrollToTopProvider = StateProvider<bool>((ref) => false);

// New provider for navigation bar visibility
// final navBarVisibilityProvider = StateProvider<bool>((ref) => true);
