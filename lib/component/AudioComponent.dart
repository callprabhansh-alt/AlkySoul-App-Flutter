

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:mighty_meditation/utils/Extensions/text_styles.dart';
import 'package:mighty_meditation/utils/colors.dart';
import '../main.dart';
import '../screen/AudioDetailScreen.dart';
import '../utils/Extensions/decorations.dart';

String error = "";
int index = 0;
int i = 0;
int currentIndex = -1;

// Create a singleton audio player for background music
AudioPlayer audioPlayer = AudioPlayer();

// Add this to track headphone connection for background music
StreamSubscription? _backgroundAudioRouteSubscription;

mMusic({int? ind, int? choiceIndex, bool? start, BuildContext? context}) async {
  i = ind!;

  try {
    // CRITICAL: Stop meditation audio if playing
    await AudioManager().setActivePlayer(audioPlayer);

    // Configure audio session for background playback
    final session = await AudioSession.instance;
    await session.configure(AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions:
      AVAudioSessionCategoryOptions.allowBluetooth |
      AVAudioSessionCategoryOptions.mixWithOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: const AndroidAudioAttributes(
        contentType: AndroidAudioContentType.music,
        usage: AndroidAudioUsage.media, // This enables background playback
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      androidWillPauseWhenDucked: false,
    ));
    await session.setActive(true);

    // CRITICAL: Setup audio route monitoring for background music
    _backgroundAudioRouteSubscription?.cancel();
    _backgroundAudioRouteSubscription = session.becomingNoisyEventStream.listen((_) {
      print('🔊 Background music: Headphones disconnected');
      stopBackgroundMusic();

      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Headphones disconnected - Background music stopped',
              textAlign: TextAlign.center,
              style: primaryTextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    // Find current index
    for (int i = 0; i < appStore.playListForNavigation.length; i++) {
      if (appStore.playListForNavigation[i] == appStore.playList[0]) {
        currentIndex = i;
        break;
      }
    }

    final itemToPlay = appStore.playListForNavigation[choiceIndex == 0 ? 0 : ind];
    final audioUrl = itemToPlay.type == 'url' ? itemToPlay.url! : itemToPlay.file!;

    print("🎵 Loading background music: $audioUrl");

    await audioPlayer.stop();
    await audioPlayer.seek(Duration.zero);

    // Create audio source with metadata for notification
    final audioSource = AudioSource.uri(
      Uri.parse(audioUrl),
      tag: MediaItem(
        id: itemToPlay.id.toString(),
        title: itemToPlay.name ?? 'Background Music',
        artist: itemToPlay.categoryName ?? 'AlkySoul',
        album: 'Background Music',
        artUri: itemToPlay.image != null ? Uri.parse(itemToPlay.image!) : null,
        duration: Duration(minutes: 10), // Set appropriate duration
      ),
    );

    await audioPlayer.setAudioSource(audioSource, preload: true);
    await audioPlayer.setLoopMode(LoopMode.one);
    await audioPlayer.setVolume(1.0);
    await audioPlayer.play();

    print("✅ Background music started with notification");

  } catch (t) {
    error = t.toString();
    print("❌ Background music error: $error");

    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languages.lblAudioNotAvailable,
            textAlign: TextAlign.center,
            style: primaryTextStyle(color: Colors.white),
          ),
          backgroundColor: primaryColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// Helper function to stop background music
Future<void> stopBackgroundMusic() async {
  try {
    _backgroundAudioRouteSubscription?.cancel();
    await audioPlayer.stop();
    await audioPlayer.seek(Duration.zero);
    print("🛑 Background music stopped");
  } catch (e) {
    print("Error stopping background music: $e");
  }
}

// Helper function to pause background music
Future<void> pauseBackgroundMusic() async {
  try {
    await audioPlayer.pause();
    print("⏸️ Background music paused");
  } catch (e) {
    print("Error pausing background music: $e");
  }
}

// Helper function to resume background music
Future<void> resumeBackgroundMusic() async {
  try {
    await audioPlayer.play();
    print("▶️ Background music resumed");
  } catch (e) {
    print("Error resuming background music: $e");
  }
}