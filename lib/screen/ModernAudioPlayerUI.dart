import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/model/DashboardResponse.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/appWidget.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:math';
import 'Auth/color_codee.dart';

class ModernAudioPlayerUI extends StatelessWidget {
  final Category playerData;
  final bool isHeadphoneConnected;
  final bool isDndEnabled;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final AudioPlayer audioPlayer;
  final VoidCallback onClose;
  final VoidCallback onPlayPause;
  final VoidCallback onFavorite;
  final bool isFavorite;
  final bool isSeries;

  const ModernAudioPlayerUI({
    Key? key,
    required this.playerData,
    required this.isHeadphoneConnected,
    required this.isDndEnabled,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.audioPlayer,
    required this.onClose,
    required this.onPlayPause,
    required this.onFavorite,
    required this.isFavorite,
    required this.isSeries,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A0E27),
            Color(0xFF1A1F3A),
            Color(0xFF0A0E27),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Animated background particles
          _buildAnimatedBackground(),

          // Blur overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.6),
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main content - NO SCROLLING, FIXED LAYOUT
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                _buildStatusBanners(),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(height: 10),
                      _buildAlbumArtwork(context),
                      _buildTrackInfo(context),
                      _buildWaveVisualization(context),
                      _buildProgressBar(context),
                      _buildCompactBufferingStatus(),  // ← ADD THIS
                      _buildPlayerControls(context),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }
// Replace the buildEnhancedProgressBar method with this corrected version:

  Widget buildEnhancedProgressBar() {
    return StreamBuilder<Duration>(
      stream: audioPlayer.positionStream,  // Changed from _audioPlayer
      builder: (context, positionSnapshot) {
        final currentPosition = positionSnapshot.data ?? Duration.zero;

        return StreamBuilder<Duration>(
          stream: audioPlayer.bufferedPositionStream,  // Changed from _audioPlayer
          builder: (context, bufferedSnapshot) {
            final buffered = bufferedSnapshot.data ?? Duration.zero;

            return Column(
              children: [
                // Progress bar container
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Stack(
                    children: [
                      // Background
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),

                      // Buffered progress (gray/lighter)
                      if (duration.inMilliseconds > 0)  // Changed from _duration
                        FractionallySizedBox(
                          widthFactor: (buffered.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: GopalCode.accentColor.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),

                      // Current progress (full color)
                      if (duration.inMilliseconds > 0)  // Changed from _duration
                        FractionallySizedBox(
                          widthFactor: (currentPosition.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  GopalCode.accentColor,
                                  GopalCode.accentColor.withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: [
                                BoxShadow(
                                  color: GopalCode.accentColor.withOpacity(0.4),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                SizedBox(height: 12),

                // Time labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(currentPosition),
                      style: TextStyle(
                        color: GopalCode.descriptionTextColor,
                        fontSize: 12,
                      ),
                    ),

                    // Show buffer percentage if still buffering
                    if (duration.inMilliseconds > 0 && buffered < duration)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: GopalCode.accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Buffer: ${((buffered.inMilliseconds / duration.inMilliseconds) * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: GopalCode.accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                    Text(
                      _formatDuration(duration),  // Changed from _duration
                      style: TextStyle(
                        color: GopalCode.descriptionTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

// Replace the buildCompactBufferingIndicator method with this corrected version:

  Widget buildCompactBufferingIndicator() {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;

        // Check if buffering or loading
        final isBuffering = processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering;

        if (!isBuffering) return SizedBox();

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: GopalCode.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(GopalCode.accentColor),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Loading audio...',
                style: TextStyle(
                  color: GopalCode.accentColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildAnimatedBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: ParticlesPainter(
          color: GopalCode.accentColor.withOpacity(0.1),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildGlassButton(
            icon: Ionicons.chevron_down,
            onTap: onClose,
          ),
          Column(
            children: [
              Text(
                "NOW PLAYING",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 4),
              Container(
                width: 30,
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      GopalCode.accentColor,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!isSeries)
            _buildGlassButton(
              icon: isFavorite ? Ionicons.heart : Ionicons.heart_outline,
              onTap: onFavorite,
              color: isFavorite ? GopalCode.accentColor : null,
            )
          else
            SizedBox(width: 48), // Placeholder for alignment
        ],
      ),
    );
  }

  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: color ?? Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildStatusBanners() {
    bool showBanners = isDndEnabled || !isHeadphoneConnected;

    if (!showBanners) return SizedBox.shrink();

    return Column(
      children: [
        if (isDndEnabled)
          _buildStatusBanner(
            icon: Ionicons.moon,
            text: "Do Not Disturb Active",
            color: GopalCode.accentColor,
          ),
        if (!isHeadphoneConnected)
          _buildStatusBanner(
            icon: Ionicons.bluetooth_outline,
            text: "AlkySoul Device Not Connected",
            color: Colors.red,
          ),
      ],
    );
  }

  Widget _buildStatusBanner({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArtwork(BuildContext context) {
    final size = context.width() * 0.55; // Reduced from 0.65

    return Container(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow rings - only when playing
          if (isHeadphoneConnected && isPlaying)
            ..._buildGlowRings(size),

          // Main artwork container
          Container(
            width: size * 0.85,
            height: size * 0.85,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.5),
              boxShadow: [
                BoxShadow(
                  color: GopalCode.accentColor.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: isPlaying ? 8 : 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  cachedImage(
                    playerData.image,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Center vinyl effect
          _buildVinylCenter(),
        ],
      ),
    );
  }

  List<Widget> _buildGlowRings(double size) {
    return List.generate(3, (index) {
      final scale = 1.0 + (index * 0.08);
      return RotatingRing(
        size: size * scale,
        duration: Duration(seconds: 8 + index * 2),
        color: GopalCode.accentColor.withOpacity(0.2 - index * 0.05),
      );
    });
  }

  Widget _buildVinylCenter() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
            Colors.transparent,
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: Center(
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackInfo(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          Text(
            playerData.name ?? "Unknown",
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: GopalCode.accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: GopalCode.accentColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              playerData.categoryName ?? "Meditation",
              style: TextStyle(
                fontSize: 13,
                color: GopalCode.accentColor,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveVisualization(BuildContext context) {
    return Container(
      height: 50,
      width: context.width() * 0.75,
      child: isPlaying && isHeadphoneConnected
          ? Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(
          35,
              (index) => Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.5),
              child: _buildWaveBar(index),
            ),
          ),
        ),
      )
          : Center(
        child: Text(
          playerData.description ?? "",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildWaveBar(int index) {
    final random = Random(index);
    final baseHeight = 4.0;
    final maxHeight = 40.0;

    return TweenAnimationBuilder(
      tween: Tween(
        begin: baseHeight,
        end: baseHeight + random.nextDouble() * maxHeight,
      ),
      duration: Duration(milliseconds: 300 + random.nextInt(400)),
      curve: Curves.easeInOut,
      builder: (context, double height, child) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 100),
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                GopalCode.accentColor,
                GopalCode.accentColor.withOpacity(0.3),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: GopalCode.accentColor.withOpacity(0.3),
                blurRadius: 4,
              ),
            ],
          ),
        );
      },
    );
  }
// Add this widget to show buffering progress in your ModernAudioPlayerUI

  Widget buildBufferingIndicator() {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;

        // Show loading indicator when buffering or loading
        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return Container(
            margin: EdgeInsets.only(top: 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          GopalCode.accentColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      processingState == ProcessingState.loading
                          ? 'Loading audio...'
                          : 'Buffering...',
                      style: TextStyle(
                        color: GopalCode.descriptionTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                // Show buffered progress
                StreamBuilder<Duration>(
                  stream: audioPlayer.bufferedPositionStream,
                  builder: (context, bufferedSnapshot) {
                    final buffered = bufferedSnapshot.data ?? Duration.zero;
                    final total = duration;

                    if (total.inMilliseconds > 0) {
                      final percent = (buffered.inMilliseconds / total.inMilliseconds * 100).clamp(0, 100);
                      return Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Buffered: ${percent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: GopalCode.descriptionTextColor.withOpacity(0.7),
                            fontSize: 10,
                          ),
                        ),
                      );
                    }
                    return SizedBox();
                  },
                ),
              ],
            ),
          );
        }

        return SizedBox();
      },
    );
  }


  Widget _buildCompactBufferingStatus() {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;

        // Only show when actively loading/buffering
        if (processingState != ProcessingState.loading &&
            processingState != ProcessingState.buffering) {
          return SizedBox();
        }

        return Container(
          margin: EdgeInsets.only(top: 8),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: GopalCode.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: GopalCode.accentColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    GopalCode.accentColor,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                processingState == ProcessingState.loading
                    ? 'Loading...'
                    : 'Buffering...',
                style: TextStyle(
                  color: GopalCode.accentColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildProgressBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: StreamBuilder<Duration>(
        stream: audioPlayer.positionStream,
        builder: (context, positionSnapshot) {
          final currentPosition = positionSnapshot.data ?? position;

          return StreamBuilder<Duration>(
            stream: audioPlayer.bufferedPositionStream,
            builder: (context, bufferedSnapshot) {
              final buffered = bufferedSnapshot.data ?? Duration.zero;

              final progress = duration.inMilliseconds > 0
                  ? currentPosition.inMilliseconds / duration.inMilliseconds
                  : 0.0;

              final bufferedProgress = duration.inMilliseconds > 0
                  ? buffered.inMilliseconds / duration.inMilliseconds
                  : 0.0;

              return Column(
                children: [
                  // Progress bar with buffering
                  Stack(
                    children: [
                      // Background track
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),

                      // Buffered progress (lighter color)
                      FractionallySizedBox(
                        widthFactor: bufferedProgress.clamp(0.0, 1.0),
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: GopalCode.accentColor.withOpacity(0.3),
                          ),
                        ),
                      ),

                      // Current progress (full color)
                      FractionallySizedBox(
                        widthFactor: progress.clamp(0.0, 1.0),
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: LinearGradient(
                              colors: [
                                GopalCode.accentColor.withOpacity(0.6),
                                GopalCode.accentColor,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: GopalCode.accentColor.withOpacity(0.4),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Progress indicator dot
                      if (progress > 0)
                        Positioned(
                          left: (context.width() - 60) * progress.clamp(0.0, 1.0) - 6,
                          top: -3,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: GopalCode.accentColor.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 10),

                  // Time labels with buffer percentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(currentPosition),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // Show buffer percentage if still buffering
                      if (duration.inMilliseconds > 0 &&
                          buffered < duration &&
                          bufferedProgress < 0.95) // Show until 95% buffered
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: GopalCode.accentColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: GopalCode.accentColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '${(bufferedProgress * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: GopalCode.accentColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      Text(
                        _formatDuration(duration),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPlayerControls(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final isActuallyPlaying = playerState?.playing ?? false;
        final processingState = playerState?.processingState ?? ProcessingState.idle;
        final isLoading = processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering;

        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            onPlayPause();
          },
          child: Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: (isHeadphoneConnected && isDndEnabled)
                  ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  GopalCode.accentColor,
                  GopalCode.accentColor.withOpacity(0.8),
                ],
              )
                  : LinearGradient(
                colors: [
                  Colors.grey.shade700,
                  Colors.grey.shade600,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: isHeadphoneConnected
                      ? GopalCode.accentColor.withOpacity(0.5)
                      : Colors.transparent,
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : Icon(
                isActuallyPlaying
                    ? Ionicons.pause
                    : Ionicons.play,
                color: Colors.white,
                size: 34,
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}

// Custom painter for animated background particles
class ParticlesPainter extends CustomPainter {
  final Color color;

  ParticlesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final random = Random(42);

    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 3 + 1;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Rotating ring widget for continuous animation
class RotatingRing extends StatefulWidget {
  final double size;
  final Duration duration;
  final Color color;

  const RotatingRing({
    Key? key,
    required this.size,
    required this.duration,
    required this.color,
  }) : super(key: key);

  @override
  RotatingRingState createState() => RotatingRingState();
}

class RotatingRingState extends State<RotatingRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * pi,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.color,
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}