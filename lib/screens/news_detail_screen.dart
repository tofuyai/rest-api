import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import 'create_news_screen.dart';

class NewsDetailScreen extends StatefulWidget {
  static const routeName = '/news-detail';
  const NewsDetailScreen({super.key});

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final _commentController = TextEditingController();
  bool _isExpanded = false;
  Future<void>? _newsFuture;
  int? _newsId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is int && _newsId != args) {
      _newsId = args;
      _newsFuture = Provider.of<NewsProvider>(
        context,
        listen: false,
      ).fetchNewsDetail(_newsId!);
    }
  }

  Future<void> _deleteNews(int id) async {
    try {
      await Provider.of<NewsProvider>(context, listen: false).deleteNews(id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _addComment(int newsId) async {
    if (_commentController.text.isEmpty) return;
    try {
      await Provider.of<NewsProvider>(
        context,
        listen: false,
      ).addComment(newsId, _commentController.text);
      _commentController.clear();
      // Refresh details to get new comment
      setState(() {
        _newsFuture = Provider.of<NewsProvider>(
          context,
          listen: false,
        ).fetchNewsDetail(newsId);
      });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _deleteComment(int newsId, int commentId) async {
    try {
      await Provider.of<NewsProvider>(
        context,
        listen: false,
      ).deleteComment(newsId, commentId);
      setState(() {
        _newsFuture = Provider.of<NewsProvider>(
          context,
          listen: false,
        ).fetchNewsDetail(newsId);
      });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_newsId == null)
      return const Scaffold(body: Center(child: Text("No News ID")));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(
                context,
              ).pushNamed(CreateNewsScreen.routeName, arguments: _newsId);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteNews(_newsId!),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _newsFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Handle errors if needed
          return Consumer<NewsProvider>(
            builder: (ctx, newsProvider, _) {
              final news = newsProvider.selectedNews;
              if (news == null)
                return const Center(child: Text('Berita tidak ditemukan'));

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tweet Header
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.grey[300],
                                  child: Text(
                                    news.title.isNotEmpty
                                        ? news.title[0].toUpperCase()
                                        : 'B',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        news.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        '@user${news.id}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Tweet Content with Read More
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  news.content,
                                  style: const TextStyle(fontSize: 18),
                                  maxLines: _isExpanded ? null : 4,
                                  overflow: _isExpanded
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                ),
                                if (news.content.length > 100) ...[
                                  const SizedBox(height: 5),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isExpanded = !_isExpanded;
                                      });
                                    },
                                    child: Text(
                                      _isExpanded
                                          ? 'Sembunyikan'
                                          : 'Baca Selengkapnya',
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Date/Time placeholder
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                            child: Text(
                              // Using created_at if available
                              news.createdAt != null
                                  ? '${news.createdAt!.hour}:${news.createdAt!.minute} · ${news.createdAt!.day}/${news.createdAt!.month}/${news.createdAt!.year}'
                                  : '10:00 AM · Dec 1, 2024',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 15,
                              ),
                            ),
                          ),

                          const Divider(),

                          // Actions
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatIcon(
                                  Icons.comment_outlined,
                                  '${news.comments.length}',
                                ),
                                _buildStatIcon(Icons.repeat, '0'),
                                _buildStatIcon(Icons.favorite_border, '0'),
                                _buildStatIcon(Icons.share_outlined, ''),
                              ],
                            ),
                          ),

                          const Divider(thickness: 1),

                          // Comments List
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: news.comments.length,
                            itemBuilder: (ctx, index) {
                              final comment = news.comments[index];
                              return Column(
                                children: [
                                  ListTile(
                                    leading: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: Colors.grey[200],
                                      child: Text(
                                        comment.user?.name.isNotEmpty == true
                                            ? comment.user!.name[0]
                                                  .toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Text(
                                          comment.user?.name ?? 'Unknown',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          '@user${comment.userId}',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        comment.content,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.more_vert,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          _deleteComment(_newsId!, comment.id),
                                    ),
                                  ),
                                  const Divider(height: 1),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Input Area
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 4.0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            decoration: const InputDecoration(
                              hintText: 'Tulis komentar...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send, color: Colors.blue),
                          onPressed: () => _addComment(_newsId!),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatIcon(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 20),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      ],
    );
  }
}
