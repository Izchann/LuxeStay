import 'package:flutter/material.dart';

/// Centralized icon constants for the hotel app UI.
///
/// Use `AppIcons` to keep icon choices consistent across screens and themes.
class AppIcons {
  AppIcons._();

  // Core navigation icons.
  static const IconData home = Icons.home;
  static const IconData bookings = Icons.bookmark;
  static const IconData profile = Icons.person;
  static const IconData search = Icons.search;
  static const IconData support = Icons.help_outline;
  static const IconData settings = Icons.settings;

  // Admin dashboard icons.
  static const IconData dashboard = Icons.dashboard;
  static const IconData hotel = Icons.hotel;
  static const IconData room = Icons.bed;
  static const IconData calendar = Icons.calendar_today;
  static const IconData user = Icons.people;
  static const IconData report = Icons.assessment;
  static const IconData analytics = Icons.trending_up;

  // Status icons.
  static const IconData success = Icons.check_circle;
  static const IconData error = Icons.cancel;
  static const IconData warning = Icons.warning;
  static const IconData notifications = Icons.notifications;

  // Utility icons.
  static const IconData close = Icons.close;
  static const IconData expand = Icons.expand_less;
  static const IconData collapse = Icons.expand_more;
  static const IconData logout = Icons.logout;
  static const IconData help = Icons.help;
  static const IconData info = Icons.info_outline;

  // Multimedia icons.
  static const IconData image = Icons.image;
  static const IconData camera = Icons.camera_alt;
  static const IconData favorite = Icons.favorite;
  static const IconData favoriteBorder = Icons.favorite_border;
  static const IconData star = Icons.star;
}
