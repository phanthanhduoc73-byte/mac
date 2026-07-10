import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../viewmodels/manga_provider.dart';
import '../../data/api/nhentai_client.dart';
import '../../data/api/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500) {
        context.read<MangaProvider>().loadMoreHome();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<MangaProvider>(
        builder: (context, provider, child) {
          if (provider.errorState != null) {
            return Center(
              child: Text(
                'Error: ${provider.errorState}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (provider.popularState.isEmpty && provider.homeState.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF7043)),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _buildHeroBanner(provider),
                _buildQuickActions(),
                if (provider.popularState.length > 1) _buildWeeklyUpdate(provider),
                if (provider.homeState.isNotEmpty) _buildRecommendGrid(provider),
                if (provider.isLoadingMoreHome)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(color: Color(0xFFFF7043)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(MangaProvider provider) {
    final heroBook = provider.popularState.isNotEmpty 
        ? provider.popularState.first 
        : (provider.homeState.isNotEmpty ? provider.homeState.first : null);

    if (heroBook == null) return const SizedBox.shrink();

    final thumbUrl = NHentaiClient.fullThumbUrl(heroBook.thumbnail, heroBook.mediaId ?? '');

    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbUrl != null)
            ClipPath(
              clipper: ArcBottomClipper(),
              child: CachedNetworkImage(
                imageUrl: thumbUrl,
                fit: BoxFit.cover,
                httpHeaders: const {
                  'User-Agent': NHentaiClient.userAgent,
                  'Referer': NHentaiClient.referer,
                },
              ),
            ),
          ClipPath(
            clipper: ArcBottomClipper(),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Text(
              heroBook.englishTitle ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircularButton(Icons.menu, () {}),
                _buildCircularButton(Icons.search, () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _QuickAction(icon: Icons.leaderboard, color: const Color(0xFFFFB74D), label: 'Ranking'),
              _QuickAction(icon: Icons.calendar_today, color: const Color(0xFF81C784), label: 'Daily'),
              _QuickAction(icon: Icons.monetization_on, color: const Color(0xFFFF8A65), label: 'Points'),
              _QuickAction(icon: Icons.local_play, color: const Color(0xFFF06292), label: 'Coupons'),
            ],
          ),
        ),
        const Divider(color: Colors.black12, thickness: 1, indent: 24, endIndent: 24),
      ],
    );
  }

  Widget _buildWeeklyUpdate(MangaProvider provider) {
    final weeklyBooks = provider.popularState.skip(1).take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Weekly Crazy Update'),
        SizedBox(
          height: 130,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: weeklyBooks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _BookCardLandscape(book: weeklyBooks[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendGrid(MangaProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Recommend'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final int crossAxisCount = width > 600 ? 4 : 2;
              final double itemWidth = (width - (crossAxisCount - 1) * 12) / crossAxisCount;
              final double itemHeight = itemWidth / 0.7 + 50; 
              
              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: provider.homeState.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: itemWidth / itemHeight,
                ),
                itemBuilder: (context, index) {
                  return _BookCardPortrait(book: provider.homeState[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _QuickAction({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black),
      ),
    );
  }
}

class _BookCardLandscape extends StatelessWidget {
  final BookLite book;

  const _BookCardLandscape({required this.book});

  @override
  Widget build(BuildContext context) {
    final thumbUrl = NHentaiClient.fullThumbUrl(book.thumbnail, book.mediaId ?? '');
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade200,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbUrl != null)
              CachedNetworkImage(
                imageUrl: thumbUrl,
                fit: BoxFit.cover,
                httpHeaders: const {
                  'User-Agent': NHentaiClient.userAgent,
                  'Referer': NHentaiClient.referer,
                },
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Text(
                book.englishTitle ?? 'Unknown',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB74D),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'HOT',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCardPortrait extends StatelessWidget {
  final BookLite book;

  const _BookCardPortrait({required this.book});

  @override
  Widget build(BuildContext context) {
    final thumbUrl = NHentaiClient.fullThumbUrl(book.thumbnail, book.mediaId ?? '');
    return GestureDetector(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.7,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade200,
              ),
              clipBehavior: Clip.antiAlias,
              child: thumbUrl != null
                  ? CachedNetworkImage(
                      imageUrl: thumbUrl,
                      fit: BoxFit.cover,
                      httpHeaders: const {
                        'User-Agent': NHentaiClient.userAgent,
                        'Referer': NHentaiClient.referer,
                      },
                    )
                  : const SizedBox(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            book.englishTitle ?? 'Unknown',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class ArcBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(size.width / 2, size.height, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
