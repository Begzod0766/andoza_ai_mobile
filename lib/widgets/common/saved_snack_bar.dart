import 'package:flutter/material.dart';

/// The «saved / sent for review» note a form shows as it closes. Floating
/// and short: the default full-width bar sat over the screen underneath
/// (the add sheet's bottom cards) for 4 s and swallowed taps there. A
/// sentence longer than a few words keeps 3 s, to be read.
SnackBar savedSnackBar(String text) => SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: text.length > 32 ? 3 : 2),
    );
