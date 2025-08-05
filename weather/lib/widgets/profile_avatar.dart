import 'dart:io';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String? photoURL;
  final String displayName;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditIcon;

  const ProfileAvatar({
    Key? key,
    this.photoURL,
    required this.displayName,
    this.radius = 40,
    this.onTap,
    this.showEditIcon = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    
    if (photoURL != null && photoURL!.isNotEmpty) {
      // Check if it's a local file path or network URL
      if (photoURL!.startsWith('http://') || photoURL!.startsWith('https://')) {
        // Network image
        avatar = CircleAvatar(
          backgroundImage: NetworkImage(photoURL!),
          radius: radius,
        );
      } else {
        // Local file
        avatar = CircleAvatar(
          backgroundImage: FileImage(File(photoURL!)),
          radius: radius,
        );
      }
    } else {
      // Default avatar with initials
      avatar = CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        radius: radius,
        child: Text(
          displayName.isNotEmpty ? displayName.substring(0, 1).toUpperCase() : 'U',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.6,
          ),
        ),
      );
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: showEditIcon
            ? Stack(
                children: [
                  avatar,
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: radius * 0.4,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              )
            : avatar,
      );
    }

    return avatar;
  }
} 