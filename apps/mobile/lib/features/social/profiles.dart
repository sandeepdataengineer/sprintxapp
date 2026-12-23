import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../auth/components.dart';
import 'articles.dart';
import 'models.dart';
import 'social_state.dart';

class MemberTile extends StatelessWidget {
  const MemberTile(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final person = members[id]!;
    return ListTile(
      onTap: () => context.push('/home/member/$id'),
      leading: MemberAvatar(id),
      title: Text(person.name, style: heading),
      subtitle: Text(person.role),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class MemberAvatar extends StatelessWidget {
  const MemberAvatar(this.id, {super.key, this.radius = 23});
  final String id;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final m = members[id]!;
    final icon = m.startup
        ? Icons.rocket_launch_outlined
        : id == 'james'
        ? Icons.handshake_outlined
        : null;
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xffebf1ff),
      foregroundColor: const Color(0xff254572),
      child: icon != null
          ? Icon(icon, size: radius * 1.25)
          : Text(
              m.name.split(' ').map((s) => s[0]).join(),
              style: TextStyle(fontSize: radius * .72, fontVariations: bold),
            ),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = members[id];
    if (person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Profile unavailable')),
      );
    }
    final network = ref.watch(networkProvider);
    final actions = ref.read(networkProvider.notifier);
    final followed = network.following.contains(id);
    final link = network.link(id);
    final posts = ref
        .watch(postsProvider)
        .where((p) => p.author == id)
        .toList();
    final tabs = [
      'Bio',
      'Passion',
      'Community',
      if (id == 'james') 'Portfolio',
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          title: Text(
            person.name,
            style: const TextStyle(fontVariations: bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Copy profile',
              onPressed: () => copyText(
                context,
                '${person.name} · ${person.role}\n${person.bio}',
              ),
              icon: const Icon(Icons.share_outlined),
            ),
          ],
        ),
        body: ListView(
          children: [
            Container(
              color: blue,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: mint, width: 3),
                        ),
                        child: MemberAvatar(
                          id,
                          radius: MediaQuery.sizeOf(context).width > 380
                              ? 54
                              : 43,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              person.role,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontVariations: bold,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 14,
                              runSpacing: 8,
                              children: [
                                _stat(
                                  person.followers + (followed ? 1 : 0),
                                  'Followers',
                                ),
                                _stat(
                                  person.connections +
                                      (link == LinkStatus.connected ? 1 : 0),
                                  'Connections',
                                ),
                                _stat(posts.length, 'Articles'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (id != 'me') ...[
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: _white,
                            onPressed: () => actions.follow(id),
                            child: Text(followed ? 'Following' : 'Follow'),
                          ),
                        ),
                        if (!person.startup) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              style: _white,
                              onPressed: () async {
                                if (link == LinkStatus.connected) {
                                  final remove = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(
                                        'Disconnect from ${person.name}?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => context.pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => context.pop(true),
                                          child: const Text('Disconnect'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (remove != true) return;
                                }
                                actions.setLink(
                                  id,
                                  link == LinkStatus.none
                                      ? LinkStatus.requested
                                      : LinkStatus.none,
                                );
                              },
                              child: Text(switch (link) {
                                LinkStatus.connected => 'Connected',
                                LinkStatus.requested => 'Requested',
                                LinkStatus.none => 'Connect',
                              }),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.black26),
                ),
                child: TabBar(
                  isScrollable:
                      MediaQuery.sizeOf(context).width < 380 ||
                      MediaQuery.textScalerOf(context).scale(14) > 16,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontVariations: bold,
                  ),
                  dividerColor: Colors.transparent,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: blue,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: ink,
                  tabs: [for (final name in tabs) Tab(text: name)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
              child: Builder(
                builder: (context) {
                  final tab = DefaultTabController.of(context);
                  return ListenableBuilder(
                    listenable: tab,
                    builder: (context, _) => switch (tabs[tab.index]) {
                      'Passion' => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            color: const Color(0xff00bcb4),
                            padding: const EdgeInsets.all(15),
                            child: const Text('Category', style: heading),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final tag in person.interests)
                                Chip(
                                  label: Text(tag),
                                  backgroundColor: Colors.white,
                                ),
                            ],
                          ),
                        ],
                      ),
                      'Community' => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.groups_outlined, size: 36),
                              const SizedBox(height: 12),
                              const Text(
                                'Community Involvement',
                                style: heading,
                              ),
                              GroupTile(person.group),
                            ],
                          ),
                        ),
                      ),
                      'Portfolio' => const _Portfolio(),
                      _ => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final section in [
                            ('About me', person.bio),
                            ('Status', person.role),
                          ])
                            Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Color(0xffdde0e8),
                                ),
                              ),
                              color: Colors.white,
                              child: ExpansionTile(
                                initiallyExpanded: true,
                                title: Text(section.$1, style: heading),
                                expandedCrossAxisAlignment:
                                    CrossAxisAlignment.start,
                                expandedAlignment: Alignment.centerLeft,
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                children: [Text(section.$2)],
                              ),
                            ),
                          const SizedBox(height: 14),
                          const Text('Latest articles', style: heading),
                          if (posts.isEmpty) const Text('No articles yet.'),
                          for (final post in posts)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: ArticleCard(post),
                            ),
                        ],
                      ),
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle get _white => FilledButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: ink,
  );
  Widget _stat(int count, String label) => Column(
    children: [
      Text(
        '$count',
        style: const TextStyle(
          fontSize: 18,
          fontVariations: bold,
          color: Colors.white,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.white)),
    ],
  );
}

class _Portfolio extends ConsumerWidget {
  const _Portfolio();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(networkProvider).offerRequested;
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Text('Investments', style: heading),
            const SizedBox(height: 12),
            for (final entry in [
              'FinTech Solutions · \$500K',
              'HealthTech Innovations · \$300K',
              'EdTech Network · \$200K',
            ])
              ListTile(contentPadding: EdgeInsets.zero, title: Text(entry)),
            const Text('Demo only. No message or payment will be sent.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: pending
                  ? null
                  : ref.read(networkProvider.notifier).requestOffer,
              style: FilledButton.styleFrom(backgroundColor: ink),
              child: Text(pending ? 'Request noted' : 'Request Offer'),
            ),
          ],
        ),
      ),
    );
  }
}

class GroupTile extends ConsumerWidget {
  const GroupTile(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(networkProvider).joinRequests.contains(index);
    return ExpansionTile(
      title: Text(communities[index]),
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            const [
              'Meet other founders, compare launch plans and find early users.',
              'Share AI prototypes and meet teams testing assistive technology.',
              'Exchange feedback on pitches and explore early-stage funding.',
            ][index],
          ),
        ),
        OutlinedButton(
          onPressed: () => ref.read(networkProvider.notifier).join(index),
          child: Text(pending ? 'Cancel request' : 'Request to join'),
        ),
      ],
    );
  }
}
