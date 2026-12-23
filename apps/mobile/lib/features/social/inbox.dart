import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import 'articles.dart';
import 'models.dart';
import 'social_state.dart';

enum InboxTab { all, mentions, replies }

const notices = [
  (
    name: 'Ashwin Bose',
    text: 'sent you a connection request.',
    time: '2m',
    tab: InboxTab.all,
    article: '',
  ),
  (
    name: 'James Ronald',
    text: 'mentioned you in Founders Circle.',
    time: '8m',
    tab: InboxTab.mentions,
    article: 'network',
  ),
  (
    name: 'Sandeep M',
    text: 'replied to your note about the demo.',
    time: '1h',
    tab: InboxTab.replies,
    article: 'ai',
  ),
  (
    name: 'Bloom Robotics',
    text: 'shared a photo and mentioned you.',
    time: '3h',
    tab: InboxTab.mentions,
    article: 'pilot',
  ),
  (
    name: 'Loop Labs',
    text: 'replied to your question about return rates.',
    time: '8h',
    tab: InboxTab.replies,
    article: 'loop',
  ),
];
const quotes = [
  '',
  'Would you like to join our feedback round?',
  'Let’s test it with the next group of founders.',
  '',
  'We’ll share the first results after our pilot.',
];

typedef InboxState = ({Set<int> unread, Set<int> archived, String? decision});
final inboxProvider = NotifierProvider<Inbox, InboxState>(Inbox.new);

class Inbox extends Notifier<InboxState> {
  @override
  InboxState build() => (unread: {0, 1}, archived: <int>{}, decision: null);

  void read([int? id]) {
    final unread = {...state.unread};
    if (id == null) {
      unread.clear();
    } else {
      unread.remove(id);
    }
    state = (
      unread: unread,
      archived: state.archived,
      decision: state.decision,
    );
  }

  void archive(int id) {
    read(id);
    state = (
      unread: state.unread,
      archived: toggle(state.archived, id),
      decision: state.decision,
    );
  }

  void respond(bool accept) {
    if (state.decision != null) return;
    if (accept) {
      ref
          .read(networkProvider.notifier)
          .setLink('ashwin', LinkStatus.connected);
    }
    read(0);
    state = (
      unread: state.unread,
      archived: state.archived,
      decision: accept ? 'Accepted' : 'Declined',
    );
  }
}

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});
  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  InboxTab _tab = InboxTab.all;
  bool _archived = false;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inboxProvider);
    final actions = ref.read(inboxProvider.notifier);
    final items = [
      for (int i = 0; i < notices.length; i++)
        if (state.archived.contains(i) == _archived) i,
    ];
    final visible = items
        .where((i) => _tab == InboxTab.all || notices[i].tab == _tab)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_archived ? 'Archive' : 'Notifications', style: heading),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: state.unread.isEmpty ? null : () => actions.read(),
            icon: const Icon(Icons.done_all),
          ),
          IconButton(
            tooltip: _archived ? 'View inbox' : 'View archive',
            onPressed: () => setState(() {
              _archived = !_archived;
              _tab = InboxTab.all;
            }),
            icon: Icon(
              _archived ? Icons.inbox_outlined : Icons.archive_outlined,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tab in InboxTab.values)
                  ChoiceChip(
                    showCheckmark: false,
                    selected: _tab == tab,
                    selectedColor: const Color(0xff202a3c),
                    labelStyle: TextStyle(
                      fontSize: 13,
                      color: _tab == tab ? Colors.white : ink,
                    ),
                    label: Text(
                      '${['All', 'Mentions', 'Replies'][tab.index]}  ${items.where((i) => tab == InboxTab.all || notices[i].tab == tab).length}',
                    ),
                    onSelected: (_) => setState(() => _tab = tab),
                  ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('No notifications here.'))
                : ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final i = visible[index];
                      final notice = notices[i];
                      final unread = state.unread.contains(i);
                      return Dismissible(
                        key: ValueKey('notice-$i-$_archived'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          color: const Color(0xff374071),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _archived ? 'Restore' : 'Archive',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        onDismissed: (_) => actions.archive(i),
                        child: Material(
                          color: unread
                              ? const Color(0xffecf3ff)
                              : Colors.white,
                          child: InkWell(
                            onTap: () {
                              actions.read(i);
                              context.push(
                                i == 0
                                    ? '/home/member/ashwin'
                                    : '/home/article/${notice.article}',
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 18, 6, 18),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Badge(
                                    isLabelVisible: unread,
                                    backgroundColor: blue,
                                    child: CircleAvatar(
                                      backgroundColor: const [
                                        Color(0xffdee5ef),
                                        Color(0xffcfece9),
                                        Color(0xfff6dcd9),
                                        Color(0xffd8e9ff),
                                        Color(0xffe6dffa),
                                      ][i],
                                      child: Text(
                                        notice.name
                                            .split(' ')
                                            .map((s) => s[0])
                                            .join(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: notice.name,
                                                style: heading.copyWith(
                                                  fontSize: 14,
                                                ),
                                              ),
                                              TextSpan(text: ' ${notice.text}'),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        if (i == 0)
                                          if (state.decision != null)
                                            Text(
                                              state.decision!,
                                              style: const TextStyle(
                                                color: blue,
                                              ),
                                            )
                                          else
                                            Wrap(
                                              spacing: 8,
                                              children: [
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor: blue,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                  onPressed: () =>
                                                      actions.respond(true),
                                                  child: const Text('Accept'),
                                                ),
                                                OutlinedButton(
                                                  onPressed: () =>
                                                      actions.respond(false),
                                                  child: const Text('Decline'),
                                                ),
                                              ],
                                            )
                                        else if (i == 3)
                                          const AspectRatio(
                                            aspectRatio: 2,
                                            child: Cover('robot'),
                                          )
                                        else
                                          Container(
                                            decoration: const BoxDecoration(
                                              border: Border(
                                                left: BorderSide(
                                                  color: Color(0xffdce4ef),
                                                  width: 3,
                                                ),
                                              ),
                                            ),
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                            ),
                                            child: Text(
                                              '“${quotes[i]}”',
                                              style: const TextStyle(
                                                color: Color(0xff56647d),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        notice.time,
                                        style: const TextStyle(
                                          color: Color(0xff53617a),
                                          fontSize: 12,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: _archived
                                            ? 'Restore'
                                            : 'Archive',
                                        onPressed: () => actions.archive(i),
                                        icon: Icon(
                                          _archived
                                              ? Icons.unarchive_outlined
                                              : Icons.archive_outlined,
                                          size: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
