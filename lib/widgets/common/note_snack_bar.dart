import 'package:flutter/material.dart';

/// A short note a form shows (saved, sent for review, a photo that would not open). Floating
/// and short: the default full-width bar sat over the screen underneath
/// (the add sheet's bottom cards) for 4 s and swallowed taps there. A
/// sentence longer than a few words keeps 3 s, to be read.
SnackBar noteSnackBar(String text) => SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: text.length > 32 ? 3 : 2),
    );
