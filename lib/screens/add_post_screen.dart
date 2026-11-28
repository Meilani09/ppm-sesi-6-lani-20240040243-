import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_app_bar.dart';

/// Form pengumuman baru. Jika sukses, layar ini `pop` dengan [Post] hasil server.
class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key, required this.service});

  final PostService service;

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  int _userId = 1;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Judul wajib diisi';
    if (text.length < 5) return 'Judul minimal 5 karakter';
    return null;
  }

  String? _validateBody(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Isi pengumuman wajib diisi';
    if (text.length < 10) return 'Isi minimal 10 karakter';
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final created = await widget.service.createPost(
        Post(
          id: 0,
          userId: _userId,
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: const GradientAppBar(title: 'Buat Pengumuman'),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        child: _errorMessage == null
                            ? const SizedBox(width: double.infinity)
                            : Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: scheme.error.withAlpha(28),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: scheme.error),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.error_outline_rounded,
                                        color: scheme.error),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(_errorMessage!)),
                                  ],
                                ),
                              ),
                      ),
                      Text(
                        'Pengirim',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var id = 1; id <= 5; id++)
                            ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor: userColor(id),
                                child: Text(
                                  '$id',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              label: Text('User $id'),
                              selected: _userId == id,
                              selectedColor: userColor(id).withAlpha(60),
                              side: BorderSide(
                                color: _userId == id
                                    ? userColor(id)
                                    : scheme.outline,
                                width: _userId == id ? 2 : 1,
                              ),
                              onSelected: (_) => setState(() => _userId = id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _titleController,
                        enabled: !_submitting,
                        maxLength: 100,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Judul Pengumuman',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                        validator: _validateTitle,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _bodyController,
                        enabled: !_submitting,
                        maxLength: 500,
                        maxLines: 6,
                        minLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Isi Pengumuman',
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 64),
                            child: Icon(Icons.notes_rounded),
                          ),
                        ),
                        validator: _validateBody,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _submitting ? null : _submit,
                          icon: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                          label: Text(
                            _submitting ? 'Mengirim...' : 'Kirim Pengumuman',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
