import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:posts_app/app.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final postsBox = await Hive.openBox<dynamic>('posts_cache');

  runApp(
    ProviderScope(
      overrides: [postsBoxProvider.overrideWithValue(postsBox)],
      child: const PostsApp(),
    ),
  );
}
