import 'package:flutter/material.dart';
import 'AudioDetailScreen.dart';
import '../model/DashboardResponse.dart';
import 'Auth/color_codee.dart';


class AllSongsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> songs;

  const AllSongsScreen({
    Key? key,
    required this.songs,
  }) : super(key: key);

  @override
  State<AllSongsScreen> createState() => _AllSongsScreenState();
}

class _AllSongsScreenState extends State<AllSongsScreen> {
  // Helper method to convert song data to Category object
  Category _songToCategory(Map<String, dynamic> song) {
    final songDetails = song['song_details'];

    String imageUrl = '';
    if (songDetails['image'] != null && songDetails['image'].isNotEmpty) {
      imageUrl = songDetails['image'].startsWith('http')
          ? songDetails['image']
          : 'https://alkylife.com/paramjal/upload/audio/${songDetails['image']}';
    }

    return Category(
      id: (int.tryParse(song['id']?.toString() ?? '0') ?? 0).toString(),
      name: songDetails['name'] ?? 'Unknown',
      image: imageUrl,
      description: songDetails['description'] ?? 'No description',
      type: songDetails['type'] ?? '',
      categoryName: songDetails['category'] ?? 'Music',
      url: songDetails['url'] ?? '',
      // Add other properties as needed
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'All Selected Course',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: GopalCode.accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: widget.songs.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_off,
              size: 64,
              color: GopalCode.disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No songs available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: GopalCode.descriptionTextColor,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.songs.length,
        itemBuilder: (context, index) {
          final song = widget.songs[index];
          final songDetails = song['song_details'];

          String imageUrl = '';
          if (songDetails['image'] != null && songDetails['image'].isNotEmpty) {
            imageUrl = songDetails['image'].startsWith('http')
                ? songDetails['image']
                : 'https://alkylife.com/paramjal/upload/audio/${songDetails['image']}';
          }

          return SongListItem(
            imageUrl: imageUrl,
            name: songDetails['name'] ?? 'Unknown',
            description: songDetails['description'] ?? 'No description',
            type: songDetails['type'] ?? '',
            createdAt: songDetails['created_at'] ?? '',
            onPlay: () {
              // Convert song to Category and navigate to AudioDetailScreen
              final songCategory = _songToCategory(song);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AudioDetailScreen(
                    data: songCategory,
                    isFromSlidingPanel: false,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class SongListItem extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String description;
  final String type;
  final String createdAt;
  final VoidCallback onPlay;

  const SongListItem({
    Key? key,
    required this.imageUrl,
    required this.name,
    required this.description,
    required this.type,
    required this.createdAt,
    required this.onPlay,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 6,
      shadowColor: GopalCode.accentColor.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: GopalCode.cardBorderColor, width: 1),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: GopalCode.cardBackgroundGradient,
        ),
        child: InkWell(
          onTap: onPlay,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Song Image with shadow and rounded corners
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: GopalCode.headingTextColor.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                      imageUrl,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 88,
                          height: 88,
                          color: GopalCode.disabledColor.withOpacity(0.3),
                          child: Icon(
                              Icons.music_note,
                              size: 42,
                              color: GopalCode.accentColor
                          ),
                        );
                      },
                    )
                        : Container(
                      width: 88,
                      height: 88,
                      color: GopalCode.disabledColor.withOpacity(0.3),
                      child: Icon(
                          Icons.music_note,
                          size: 42,
                          color: GopalCode.accentColor
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Song Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: GopalCode.headingTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: GopalCode.descriptionTextColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                    ],
                  ),
                ),
                // Play button with gradient and shadow
              ],
            ),
          ),
        ),
      ),
    );
  }
}