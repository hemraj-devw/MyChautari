import 'package:flutter/material.dart';

/// One MyChautari onboarding slide. Text keys go through storedLanguage.
class OnBordingData {
  final IconData? icon;
  final bool useLeaf;
  final String title;
  final String description;

  const OnBordingData(
      {this.icon,
      this.useLeaf = false,
      required this.title,
      required this.description});
}

const List<OnBordingData> onBordingDataList = [
  OnBordingData(
      icon: Icons.home_work_outlined,
      title: "Find a room or job",
      description:
          "Rooms, jobs, things to buy and local services from Nepalis across Australia."),
  OnBordingData(
      icon: Icons.post_add_outlined,
      title: "Post free in minutes",
      description:
          "Add a few details and photos and your ad is live. No fees to post."),
  OnBordingData(
      useLeaf: true,
      title: "A trusted Nepali community in Australia",
      description:
          "Message posters safely, save ads you like and help each other out."),
];
