import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../auth/components.dart';
import '../auth/preview_accounts.dart';
import 'articles.dart';
import 'inbox.dart';
import 'models.dart';
import 'profiles.dart';
import 'social_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeState();
}

class _HomeState extends ConsumerState<HomeScreen> {
  int _index = 0;
  int _city = 0;
  int _feedVersion = 0;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _navigate(int index) async {
    FocusScope.of(context).unfocus();
    if (index == 2) {
      final published = await context.push<bool>('/home/publish', extra: _city);
      if (mounted && published == true) {
        setState(() {
          _index = 0;
          _feedVersion++;
        });
      }
    } else {
      setState(() => _index = index);
    }
  }

  void _logout() {
    ref.read(previewAccounts).signOut();
    context.go('/sign-in');
    ref.invalidate(postsProvider);
    ref.invalidate(networkProvider);
    ref.invalidate(inboxProvider);
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(postsProvider);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          _Feed(
            key: ValueKey(_feedVersion),
            city: _city,
            onCity: (city) => setState(() => _city = city),
            onSearch: () => _navigate(1),
          ),
          _Explore(_query),
          const SizedBox.shrink(),
          ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 24,
              16,
              20,
            ),
            children: [
              const Text('Community', style: heading),
              const SizedBox(height: 16),
              const Text(
                'Explore local demo groups. Requests stay in this session.',
              ),
              for (int i = 0; i < communities.length; i++) GroupTile(i),
            ],
          ),
          ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 16,
              16,
              24,
            ),
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Profile', style: heading)),
                  TextButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
              const MemberTile('me'),
              const Divider(),
              const Text('People to discover', style: heading),
              const MemberTile('james'),
              const MemberTile('ashwin'),
              const Divider(),
              for (final saved in [false, true]) ...[
                Text(saved ? 'Saved articles' : 'My articles', style: heading),
                const SizedBox(height: 10),
                if (!posts.any((p) => saved ? p.saved : p.author == 'me'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Text(
                      saved
                          ? 'No bookmarks yet.'
                          : 'Use Publish to write your first article.',
                    ),
                  ),
                for (final post in posts.where(
                  (p) => saved ? p.saved : p.author == 'me',
                ))
                  ArticleCard(post),
              ],
            ],
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 82,
        backgroundColor: const Color(0xff1d1b20),
        indicatorColor: const Color(0xff3859ff),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(color: Colors.white, fontSize: 11, fontVariations: bold),
        ),
        selectedIndex: _index,
        onDestinationSelected: _navigate,
        destinations: [
          for (final item in [
            (Icons.home_outlined, 'Home'),
            (Icons.language, 'Explore'),
            (Icons.add_circle_outline, 'Publish'),
            (Icons.chat_bubble_outline, 'Community'),
            (Icons.person_outline, 'Profile'),
          ])
            NavigationDestination(
              icon: Icon(item.$1, color: Colors.white),
              label: item.$2,
            ),
        ],
      ),
    );
  }
}

class _Feed extends ConsumerStatefulWidget {
  const _Feed({
    super.key,
    required this.city,
    required this.onCity,
    required this.onSearch,
  });
  final int city;
  final ValueChanged<int> onCity;
  final VoidCallback onSearch;
  @override
  ConsumerState<_Feed> createState() => _FeedState();
}

class _FeedState extends ConsumerState<_Feed> {
  String? _topic;
  bool _nearby = false;
  bool _connections = false;

  Future<void> _filter() async {
    final option = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All locations'),
              onTap: () => context.pop('all'),
            ),
            ListTile(
              title: Text('Only ${cities[widget.city]}'),
              onTap: () => context.pop('local'),
            ),
            ListTile(
              title: const Text('Clear all filters'),
              onTap: () => context.pop('clear'),
            ),
          ],
        ),
      ),
    );
    if (mounted && option != null) {
      setState(() {
        _nearby = option == 'local';
        if (option == 'clear') _topic = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tall = MediaQuery.sizeOf(context).height >= 800;
    final unread = ref.watch(inboxProvider).unread.length;
    final posts = ref
        .watch(postsProvider)
        .where(
          (p) =>
              (_topic == null || p.topic == _topic) &&
              (!_nearby || p.city == widget.city),
        )
        .toList();
    final network = ref.watch(networkProvider);
    final connected = members.keys.where(
      (id) => network.link(id) == LinkStatus.connected,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff84ecfb), Color(0xffe3ddff), Color(0xffdacdfc)],
          stops: [0, .27, 1],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  tall ? 54 : 25,
                  14,
                  tall ? 38 : 24,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: widget.onSearch,
                      tooltip: 'Search',
                      icon: const Icon(Icons.search, size: 28),
                    ),
                    Expanded(
                      child: PopupMenuButton<int>(
                        tooltip: 'Choose location',
                        onSelected: widget.onCity,
                        itemBuilder: (_) => [
                          for (int i = 0; i < cities.length; i++)
                            PopupMenuItem(value: i, child: Text(cities[i])),
                        ],
                        child: Column(
                          children: [
                            const Text(
                              'Current Location',
                              style: TextStyle(
                                color: Color(0xff285371),
                                fontSize: 12,
                              ),
                            ),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  cities[widget.city],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xff173fc3),
                                    fontVariations: bold,
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_drop_down,
                                  color: Color(0xff173fc3),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/home/notifications'),
                      icon: Badge(
                        isLabelVisible: unread > 0,
                        label: Text('$unread'),
                        child: const Icon(Icons.notifications_none, size: 28),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_connections)
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    spacing: 8,
                    children: [
                      ActionChip(
                        backgroundColor: const Color(0xff5951ee),
                        avatar: const Icon(
                          Icons.filter_list,
                          size: 17,
                          color: Colors.white,
                        ),
                        label: Text(
                          _nearby ? 'Nearby' : 'Filters',
                          style: const TextStyle(color: Colors.white),
                        ),
                        onPressed: _filter,
                      ),
                      for (final label in topics)
                        ChoiceChip(
                          selected: _topic == label,
                          label: Text(label),
                          backgroundColor: Colors.transparent,
                          selectedColor: Colors.white,
                          side: const BorderSide(color: blue),
                          onSelected: (v) =>
                              setState(() => _topic = v ? label : null),
                        ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: tall ? 22 : 12, bottom: 6),
                child: Row(
                  children: [
                    for (final value in [false, true])
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: _connections == value
                                    ? ink
                                    : Colors.black12,
                                width: 1.4,
                              ),
                            ),
                          ),
                          child: TextButton(
                            onPressed: () =>
                                setState(() => _connections = value),
                            child: Text(
                              value ? 'Connections' : 'Trending Articles',
                              style: TextStyle(
                                fontSize: 16,
                                color: _connections == value
                                    ? ink
                                    : const Color(0xff685e79),
                                fontVariations: _connections == value
                                    ? bold
                                    : medium,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (_connections)
              SliverList.list(
                children: [
                  if (connected.isEmpty)
                    const ListTile(title: Text('No connections yet.')),
                  for (final id in connected) MemberTile(id),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Discover people', style: heading),
                  ),
                  for (final id in members.keys.where(
                    (id) =>
                        id != 'me' &&
                        !members[id]!.startup &&
                        !connected.contains(id),
                  ))
                    MemberTile(id),
                ],
              )
            else if (posts.isEmpty)
              SliverToBoxAdapter(
                child: TextButton(
                  onPressed: () => setState(() {
                    _topic = null;
                    _nearby = false;
                  }),
                  child: const Text('No matches. Clear filters'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                sliver: SliverList.separated(
                  itemCount: posts.length,
                  itemBuilder: (_, i) => ArticleCard(posts[i]),
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Explore extends ConsumerWidget {
  const _Explore(this.controller);
  final TextEditingController controller;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsProvider);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 20, 14, 0),
        child: Column(
          children: [
            SearchBar(
              controller: controller,
              hintText: 'Search people, startups and articles',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              trailing: [
                IconButton(
                  tooltip: 'Clear search',
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) {
                  final query = value.text.trim().toLowerCase();
                  final matches = members.keys.where((id) {
                    final m = members[id]!;
                    return id != 'me' &&
                        [
                          m.name,
                          m.role,
                          m.bio,
                          ...m.interests,
                        ].any((s) => s.toLowerCase().contains(query));
                  });
                  final articles = posts.where((p) => p.matches(query));
                  return ListView(
                    key: ValueKey(query),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      if (matches.isEmpty && articles.isEmpty)
                        const ListTile(
                          title: Text('No results. Try another search.'),
                        ),
                      for (final startup in [false, true])
                        if (matches.any(
                          (id) => members[id]!.startup == startup,
                        )) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: Text(
                              startup ? 'Startups' : 'People',
                              style: heading,
                            ),
                          ),
                          for (final id in matches.where(
                            (id) => members[id]!.startup == startup,
                          ))
                            MemberTile(id),
                        ],
                      if (articles.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Text('Articles', style: heading),
                        ),
                      for (final post in articles) ArticleCard(post),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
