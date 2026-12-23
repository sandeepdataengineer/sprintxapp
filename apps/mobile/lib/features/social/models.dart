import 'dart:typed_data';

const topics = ['Founders', 'Investments', 'AI Startups', 'Entrepreneurs'];
const cities = ['New York, USA', 'Bengaluru, India', 'London, UK'];
const communities = ['Founders Circle', 'AI Builders', 'Investor Hub'];
const covers = ['robot', 'bulbs', 'launch', 'community'];

enum LinkStatus { none, requested, connected }

class Member {
  const Member(
    this.name,
    this.role,
    this.bio,
    this.interests, {
    this.followers = 0,
    this.connections = 0,
    this.startup = false,
    this.group = 0,
  });
  final String name, role, bio;
  final List<String> interests;
  final int followers, connections, group;
  final bool startup;
}

const members = <String, Member>{
  'james': Member(
    'James Ronald',
    'Investor VC',
    'Angel investor focused on disruptive innovation. Passionate about tech startups and social impact.',
    [
      'Founder',
      'Investor',
      'Venture Capitalist (VC)',
      'Angel Investor',
      'Accelerator/Incubator',
      'Corporate Innovator',
      'Student/Researcher',
    ],
    followers: 1208,
    connections: 20,
    group: 2,
  ),
  'sandeep': Member(
    'Sandeep M',
    'Founder at SprintX',
    'I connect first-time founders with mentors, collaborators and early backers.',
    ['Founders', 'Mentorship', 'AI Startups'],
    followers: 714,
    connections: 96,
  ),
  'ashwin': Member(
    'Ashwin Bose',
    'Product designer',
    'I turn early ideas into prototypes and help teams run their first customer interviews.',
    ['Design', 'Entrepreneurs'],
    followers: 218,
    connections: 31,
  ),
  'bloom': Member(
    'Bloom Robotics',
    'Startup · Assistive technology',
    'We build companion robots that help children practice new skills through play. Our team is looking for research partners.',
    ['AI Startups', 'Robotics', 'Education'],
    followers: 421,
    startup: true,
    group: 1,
  ),
  'loop': Member(
    'Loop Labs',
    'Startup · Circular economy',
    'Our reusable delivery boxes travel between independent stores and customers. We are piloting a neighborhood return network.',
    ['Founders', 'Climate tech'],
    followers: 143,
    startup: true,
  ),
  'me': Member(
    'You',
    'SprintX demo member',
    'Your posts and saved articles are available during this preview.',
    ['Startups', 'Technology'],
  ),
};

class Article {
  const Article({
    required this.id,
    required this.author,
    required this.title,
    required this.body,
    required this.topic,
    required this.cover,
    this.city = 0,
    this.photo,
    this.rating,
    this.likes = 0,
    this.liked = false,
    this.saved = false,
    this.comments = const [],
  });
  final String id, author, title, body, topic, cover;
  final int city, likes;
  final Uint8List? photo;
  final double? rating;
  final bool liked, saved;
  final List<String> comments;

  Article copyWith({bool? liked, bool? saved, List<String>? comments}) =>
      Article(
        id: id,
        author: author,
        title: title,
        body: body,
        topic: topic,
        cover: cover,
        photo: photo,
        city: city,
        rating: rating,
        likes: likes,
        liked: liked ?? this.liked,
        saved: saved ?? this.saved,
        comments: comments ?? this.comments,
      );

  bool matches(String query) => [
    title,
    body,
    topic,
    members[author]!.name,
  ].any((s) => s.toLowerCase().contains(query.trim().toLowerCase()));
}

const initialPosts = [
  Article(
    id: 'ai',
    author: 'sandeep',
    title: 'AI – Innovation and fund investments',
    body:
        'Where should an AI startup invest its first round? At Bloom Robotics, the most useful test came from watching a child offer a robot a flower. The machine could identify the flower, but it missed the invitation to play.\n\nThe team rewrote the interaction and tested it with families. A slower response gave children time to choose what happened next.\n\nFor founders, a useful pitch starts with the original problem, shows what changed and explains how the next round will test that change.',
    topic: 'AI Startups',
    cover: 'robot',
    rating: 4.5,
    likes: 84,
  ),
  Article(
    id: 'network',
    author: 'james',
    title: 'Is SprintX the right platform to connect?',
    body:
        'The most useful introductions begin with a specific question. Before reaching out, describe who you want to meet and the problem you are working on.\n\nA founder in our group asked for feedback on a two-minute demo. Within a week she had three interviews and a partner for a pilot.\n\nTry opening a conversation by offering a small piece of help in return.',
    topic: 'Founders',
    cover: 'bulbs',
    rating: 4,
    likes: 67,
  ),
  Article(
    id: 'pilot',
    author: 'bloom',
    title: 'From first prototype to classroom pilot',
    body:
        'Our team is inviting educators to test a robot that takes turns telling stories. We want to learn how teachers adapt it to different classrooms. Feedback will shape the next prototype.',
    topic: 'Entrepreneurs',
    cover: 'launch',
    city: 1,
    rating: 5,
    likes: 23,
  ),
  Article(
    id: 'capital',
    author: 'james',
    title: 'What makes a seed round work?',
    body:
        'Define the next milestone before deciding how much to raise. Write down the experiments needed to get there and budget for one that fails.\n\nAsk investors which customers they can introduce you to while you run those experiments.',
    topic: 'Investments',
    cover: 'community',
    city: 2,
    rating: 4.5,
    likes: 39,
  ),
  Article(
    id: 'loop',
    author: 'loop',
    title: 'A second life for delivery boxes',
    body:
        'We asked five shops to share a pool of reusable boxes. Customers can bring an empty box to any participating shop. Next we will measure how many journeys each box makes.',
    topic: 'Founders',
    cover: 'bulbs',
    city: 1,
    likes: 14,
  ),
];
