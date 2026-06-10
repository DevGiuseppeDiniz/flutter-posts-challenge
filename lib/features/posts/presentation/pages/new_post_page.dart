import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';
import 'package:posts_app/features/posts/presentation/validators/post_form_validators.dart';

class NewPostPage extends ConsumerStatefulWidget {
  const NewPostPage({super.key});

  @override
  ConsumerState<NewPostPage> createState() => _NewPostPageState();
}

class _NewPostPageState extends ConsumerState<NewPostPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo post')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Compartilhe uma ideia',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Preencha os campos abaixo. O post ficará salvo '
                      'neste dispositivo.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      key: const Key('titleField'),
                      controller: _titleController,
                      enabled: !_isSubmitting,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        hintText: 'Digite um título objetivo',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: PostFormValidators.title,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('bodyField'),
                      controller: _bodyController,
                      enabled: !_isSubmitting,
                      minLines: 5,
                      maxLines: 8,
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        hintText: 'Descreva o conteúdo do post',
                        prefixIcon: Icon(Icons.notes),
                      ),
                      validator: PostFormValidators.body,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const Key('submitButton'),
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: Text(
                        _isSubmitting ? 'Publicando...' : 'Publicar post',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final post = await ref
          .read(postsControllerProvider.notifier)
          .createPost(
            title: _titleController.text.trim(),
            body: _bodyController.text.trim(),
          );
      if (mounted) {
        context.pop(post);
      }
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível publicar. Confira sua conexão e tente novamente.',
          ),
        ),
      );
    }
  }
}
