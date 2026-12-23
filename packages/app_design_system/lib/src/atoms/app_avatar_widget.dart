import 'package:flutter/material.dart';

import 'avatar_initials_format.dart';

/// A round avatar with the initials of [name], or the picture at [imageUrl]
/// over them once it loads; the initials stay when it can't.
class AppAvatarWidget extends StatelessWidget {
  const AppAvatarWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 20,
    this.initialsFormat = const AvatarInitialsFormat(),
  });

  final String name;

  final String? imageUrl;

  final double radius;

  final AvatarInitialsFormat initialsFormat;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final imageUrl = this.imageUrl;
    final initials = initialsFormat.initialsOf(name);

    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
      foregroundImage: imageUrl == null ? null : NetworkImage(imageUrl),
      child: initials.isEmpty
          ? Icon(Icons.person_outline, size: radius)
          : Text(initials, style: TextStyle(fontSize: radius * 0.8)),
    );
  }
}
