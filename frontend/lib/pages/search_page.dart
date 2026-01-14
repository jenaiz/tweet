import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../providers/search_provider.dart';
import '../features/timeline/widgets/post_card.dart';
import '../core/models/user_model.dart';
import '../models/search_model.dart';
import '../features/user/presentation/pages/user_profile_page.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref
            .read(searchTabIndexProvider.notifier)
            .setIndex(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchQueryProvider.notifier).setQuery(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Buscar en Twitter',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          style: const TextStyle(fontSize: 16),
          onChanged: _onSearchChanged,
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Usuarios'),
            Tab(text: 'Hashtags'),
          ],
        ),
      ),
      body: searchQuery.isEmpty
          ? _buildTrendingSection()
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPostsTab(searchQuery),
                _buildUsersTab(searchQuery),
                _buildHashtagsTab(searchQuery),
              ],
            ),
    );
  }

  Widget _buildTrendingSection() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Tendencias para ti',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          _buildTrendingHashtags(),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Posts populares',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          _buildTrendingPosts(),
        ],
      ),
    );
  }

  Widget _buildTrendingHashtags() {
    final trendingAsync = ref.watch(trendingHashtagsProvider);

    return trendingAsync.when(
      data: (trending) {
        if (trending.hashtags.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No hay tendencias disponibles'),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trending.hashtags.length,
          itemBuilder: (context, index) {
            final hashtag = trending.hashtags[index];
            return _buildHashtagTile(hashtag);
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildTrendingPosts() {
    final trendingAsync = ref.watch(trendingPostsProvider);

    return trendingAsync.when(
      data: (trending) {
        if (trending.posts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No hay posts populares'),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trending.posts.length,
          itemBuilder: (context, index) {
            return PostCard(post: trending.posts[index]);
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildPostsTab(String query) {
    final searchAsync = ref.watch(
      postSearchProvider({'query': query, 'page': 1}),
    );

    return searchAsync.when(
      data: (results) {
        if (results.posts.isEmpty) {
          return Center(child: Text('No se encontraron posts para "$query"'));
        }
        return ListView.builder(
          itemCount: results.posts.length,
          itemBuilder: (context, index) {
            return PostCard(post: results.posts[index]);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildUsersTab(String query) {
    final searchAsync = ref.watch(
      userSearchProvider({'query': query, 'page': 1}),
    );

    return searchAsync.when(
      data: (results) {
        if (results.users.isEmpty) {
          return Center(
            child: Text('No se encontraron usuarios para "$query"'),
          );
        }
        return ListView.builder(
          itemCount: results.users.length,
          itemBuilder: (context, index) {
            return _buildUserTile(results.users[index]);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildHashtagsTab(String query) {
    final searchAsync = ref.watch(
      hashtagSearchProvider({'query': query, 'page': 1}),
    );

    return searchAsync.when(
      data: (results) {
        if (results.hashtags.isEmpty) {
          return Center(
            child: Text('No se encontraron hashtags para "$query"'),
          );
        }
        return ListView.builder(
          itemCount: results.hashtags.length,
          itemBuilder: (context, index) {
            return _buildHashtagTile(results.hashtags[index]);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildUserTile(UserModel user) {
    final profile = user.profile;
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: profile?.avatarUrl != null
            ? NetworkImage(profile!.avatarUrl!)
            : null,
        child: profile?.avatarUrl == null
            ? Text(user.username[0].toUpperCase())
            : null,
      ),
      title: Text(
        profile?.displayName ?? user.username,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('@${user.username}'),
          if (profile?.bio != null && profile!.bio!.isNotEmpty)
            Text(profile.bio!, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
      trailing: Text(
        '${profile?.followersCount ?? 0} seguidores',
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserProfilePage(username: user.username),
          ),
        );
      },
    );
  }

  Widget _buildHashtagTile(HashtagModel hashtag) {
    return ListTile(
      leading: const Icon(Icons.tag, color: Colors.blue),
      title: Text(
        '#${hashtag.tag}',
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
      ),
      subtitle: Text('${hashtag.usageCount} posts'),
      onTap: () {
        // Navigate to hashtag posts or set search query
        _searchController.text = hashtag.tag;
        _onSearchChanged(hashtag.tag);
        _tabController.animateTo(0); // Switch to Posts tab
      },
    );
  }
}
