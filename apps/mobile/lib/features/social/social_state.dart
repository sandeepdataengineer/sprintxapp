import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';

final postsProvider = NotifierProvider<Posts, List<Article>>(Posts.new);

class Posts extends Notifier<List<Article>> {
  @override
  List<Article> build() => initialPosts;

  void publish({
    required String title,
    required String body,
    required String topic,
    required int city,
    required String cover,
    Uint8List? photo,
  }) {
    if (title.trim().isEmpty || body.trim().isEmpty) return;
    state = [
      Article(
        id: 'local-${state.length}',
        author: 'me',
        title: title.trim(),
        body: body.trim(),
        topic: topic,
        cover: cover,
        city: city,
        photo: photo,
      ),
      ...state,
    ];
  }

  void _update(String id, Article Function(Article) update) {
    state = [for (final post in state) post.id == id ? update(post) : post];
  }

  void like(String id) => _update(id, (p) => p.copyWith(liked: !p.liked));
  void save(String id) => _update(id, (p) => p.copyWith(saved: !p.saved));
  void comment(String id, String text) {
    if (text.trim().isEmpty) return;
    _update(id, (p) => p.copyWith(comments: [...p.comments, text.trim()]));
  }
}

Set<T> toggle<T>(Set<T> values, T value) =>
    values.contains(value) ? ({...values}..remove(value)) : {...values, value};

class Network {
  const Network({
    this.following = const {},
    this.links = const {'sandeep': LinkStatus.connected},
    this.joinRequests = const {},
    this.offerRequested = false,
  });
  final Set<String> following;
  final Map<String, LinkStatus> links;
  final Set<int> joinRequests;
  final bool offerRequested;
  LinkStatus link(String id) => links[id] ?? LinkStatus.none;
  Network copyWith({
    Set<String>? following,
    Map<String, LinkStatus>? links,
    Set<int>? joinRequests,
    bool? offerRequested,
  }) => Network(
    following: following ?? this.following,
    links: links ?? this.links,
    joinRequests: joinRequests ?? this.joinRequests,
    offerRequested: offerRequested ?? this.offerRequested,
  );
}

final networkProvider = NotifierProvider<NetworkActions, Network>(
  NetworkActions.new,
);

class NetworkActions extends Notifier<Network> {
  @override
  Network build() => const Network();
  void follow(String id) =>
      state = state.copyWith(following: toggle(state.following, id));
  void setLink(String id, LinkStatus status) =>
      state = state.copyWith(links: {...state.links, id: status});
  void join(int group) =>
      state = state.copyWith(joinRequests: toggle(state.joinRequests, group));
  void requestOffer() => state = state.copyWith(offerRequested: true);
}
