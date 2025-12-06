import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';

class CreateNewsScreen extends StatefulWidget {
  static const routeName = '/create-news';
  const CreateNewsScreen({super.key});

  @override
  State<CreateNewsScreen> createState() => _CreateNewsScreenState();
}

class _CreateNewsScreenState extends State<CreateNewsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  int? _newsId; // If editing

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is int) {
      _newsId = args;
      final news = Provider.of<NewsProvider>(
        context,
        listen: false,
      ).selectedNews;
      if (news != null && news.id == _newsId) {
        _titleController.text = news.title;
        _contentController.text = news.content;
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<NewsProvider>(context, listen: false);
    try {
      if (_newsId == null) {
        await provider.createNews(
          _titleController.text,
          _contentController.text,
          null,
        );
      } else {
        await provider.updateNews(
          _newsId!,
          _titleController.text,
          _contentController.text,
          null,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_newsId == null ? 'Posting Berita' : 'Edit Berita'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Berita'),
                validator: (val) => val!.isEmpty ? 'Masukkan judul' : null,
              ),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(labelText: 'Isi Berita...'),
                maxLines: 5,
                validator: (val) => val!.isEmpty ? 'Masukkan isi berita' : null,
              ),
              const SizedBox(height: 20),
              Consumer<NewsProvider>(
                builder: (ctx, news, _) => news.isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submit,
                        child: Text(_newsId == null ? 'Kirim' : 'Update'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
