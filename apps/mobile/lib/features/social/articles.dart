import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../auth/components.dart';
import 'models.dart';
import 'social_state.dart';

const heading = TextStyle(fontSize: 17, fontVariations: bold, color: ink);

class Cover extends StatelessWidget {
  const Cover(this.cover, {super.key, this.photo});
  final String cover;
  final Uint8List? photo;
  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return Image.memory(photo!, fit: BoxFit.cover, cacheWidth: 1000);
    }
    if (cover == 'bulbs' || cover == 'robot') {
      return Image.asset(
        'assets/images/$cover.png',
        fit: BoxFit.cover,
        cacheWidth: 1000,
      );
    }
    return ColoredBox(
      color: const Color(0xffe2fbf4),
      child: SvgPicture.asset('assets/images/$cover.svg'),
    );
  }
}

Future<void> copyText(BuildContext context, String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showNotice(context, 'Copied to clipboard');
  } on PlatformException {
    if (context.mounted) showNotice(context, 'Clipboard unavailable');
  }
}

class ArticleOptions extends ConsumerWidget {
  const ArticleOptions(this.post, {super.key});
  final Article post;
  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    tooltip: 'Article options',
    icon: const CircleAvatar(
      radius: 17,
      backgroundColor: Color(0xefffffff),
      child: Icon(Icons.more_horiz, color: ink, size: 21),
    ),
    onSelected: (value) {
      if (value == 'share') {
        copyText(
          context,
          '${post.title}\n${members[post.author]!.name} · SprintX\n\n${post.body}',
        );
      } else {
        ref.read(postsProvider.notifier).save(post.id);
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(
        value: 'save',
        child: Text(post.saved ? 'Remove bookmark' : 'Save article'),
      ),
      const PopupMenuItem(value: 'share', child: Text('Copy to share')),
    ],
  );
}

class ArticleCard extends StatelessWidget {
  const ArticleCard(this.post, {super.key});
  final Article post;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/home/article/${post.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2.05,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Cover(post.cover, photo: post.photo),
                Positioned(right: 5, top: 5, child: ArticleOptions(post)),
                if (post.saved)
                  const Positioned(
                    left: 12,
                    top: 0,
                    child: Icon(
                      Icons.bookmark,
                      color: blue,
                      size: 33,
                      semanticLabel: 'Saved',
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: heading,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${members[post.author]!.name}  ·  ${post.topic}',
                        style: const TextStyle(color: Color(0xff646977)),
                      ),
                      const SizedBox(height: 6),
                      if (post.rating != null)
                        Semantics(
                          label: '${post.rating} out of 5',
                          child: Row(
                            children: [
                              for (var i = 1; i <= 5; i++)
                                Icon(
                                  i <= post.rating!
                                      ? Icons.star
                                      : i - post.rating! < 1
                                      ? Icons.star_half
                                      : Icons.star_border,
                                  size: 20,
                                  color: ink,
                                ),
                            ],
                          ),
                        )
                      else
                        Text(
                          post.author == 'me' ? 'Your post' : 'New article',
                          style: const TextStyle(color: blue),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 21),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ArticleScreen extends ConsumerStatefulWidget {
  const ArticleScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends ConsumerState<ArticleScreen> {
  final _draft = TextEditingController();
  final _pages = PageController(viewportFraction: .86);
  @override
  void dispose() {
    _draft.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(postsProvider);
    final current = posts.where((p) => p.id == widget.id).firstOrNull;
    if (current == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Article unavailable')),
      );
    }
    final author = members[current.author]!;
    final actions = ref.read(postsProvider.notifier);
    final related = [current, ...posts.where((p) => p.id != current.id)];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: const BackButton(),
        actions: [ArticleOptions(current)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 46),
        children: [
          AspectRatio(
            aspectRatio: 1.36,
            child: PageView.builder(
              padEnds: false,
              controller: _pages,
              itemCount: related.length,
              itemBuilder: (context, i) {
                final item = related[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Cover(item.cover, photo: item.photo),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xbb000000)],
                              stops: [.4, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          right: 12,
                          bottom: 14,
                          child: Row(
                            children: [
                              if (i == 0)
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 18,
                                ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  i == 0
                                      ? '${item.rating ?? 'New'}   ·   ${item.topic}'
                                      : item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontVariations: bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i > 0)
                          TextButton(
                            onPressed: () => context.pushReplacement(
                              '/home/article/${item.id}',
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              semanticLabel: 'Open related article',
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            title: Text(author.name, style: heading),
            subtitle: Text(author.role),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => context.push('/home/member/${current.author}'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 14),
                SelectableText(
                  current.body,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.55,
                    color: Color(0xff505569),
                    fontVariations: medium,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => actions.like(current.id),
                icon: Icon(
                  current.liked ? Icons.favorite : Icons.favorite_border,
                ),
                label: Text('${current.likes + (current.liked ? 1 : 0)} likes'),
              ),
              IconButton(
                tooltip: current.saved ? 'Unsave' : 'Save',
                onPressed: () => actions.save(current.id),
                icon: Icon(
                  current.saved ? Icons.bookmark : Icons.bookmark_border,
                ),
              ),
              IconButton(
                tooltip: 'Copy to share',
                onPressed: () =>
                    copyText(context, '${current.title}\n\n${current.body}'),
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
          const Divider(),
          Text('Comments (${current.comments.length})', style: heading),
          for (final comment in current.comments)
            ListTile(title: const Text('You'), subtitle: Text(comment)),
          const SizedBox(height: 12),
          TextField(
            controller: _draft,
            maxLength: 500,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Add a comment',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Post comment',
                onPressed: () {
                  actions.comment(current.id, _draft.text);
                  _draft.clear();
                  FocusScope.of(context).unfocus();
                },
                icon: const Icon(Icons.send_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
