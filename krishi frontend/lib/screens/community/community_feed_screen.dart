import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/post_model.dart';
import '../../services/community_service.dart';
import '../../providers/auth_provider.dart';

class CommunityFeedScreen extends StatefulWidget {
  @override
  _CommunityFeedScreenState createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  final CommunityService _communityService = CommunityService();
  List<PostModel> _posts = [];
  bool _isLoading = true;
  
  final TextEditingController _postController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      final posts = await _communityService.fetchPosts();
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load posts')),
      );
    }
  }

  Future<void> _createPost() async {
    if (_postController.text.trim().isEmpty) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final authorName = authProvider.user?.name ?? 'Farmer';

    try {
      final newPost = await _communityService.createPost(
        _postController.text.trim(),
        authorName,
      );
      setState(() {
        _posts.insert(0, newPost);
        _postController.clear();
      });
      Navigator.pop(context); // Close dialog
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create post')),
      );
    }
  }

  void _showCreatePostDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Create a Post'),
        content: TextField(
          controller: _postController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Share a crop issue or farming tip...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _createPost,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Post'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLike(PostModel post, int index) async {
    try {
      final liked = await _communityService.toggleLike(post.id);
      setState(() {
        _posts[index].isLikedByMe = liked;
        if (liked) {
          _posts[index] = PostModel(
            id: post.id,
            userId: post.userId,
            authorName: post.authorName,
            content: post.content,
            createdAt: post.createdAt,
            likesCount: post.likesCount + 1,
            comments: post.comments,
            isLikedByMe: liked,
          );
        } else {
           _posts[index] = PostModel(
            id: post.id,
            userId: post.userId,
            authorName: post.authorName,
            content: post.content,
            createdAt: post.createdAt,
            likesCount: post.likesCount - 1,
            comments: post.comments,
            isLikedByMe: liked,
          );
        }
      });
    } catch (e) {
      // ignore
    }
  }

  void _showCommentsDialog(PostModel post, int postIndex) {
    final TextEditingController _commentController = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16, right: 16, top: 16
            ),
            child: Container(
              height: 400,
              child: Column(
                children: [
                  Text('Comments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: post.comments.length,
                      itemBuilder: (context, i) {
                        final comment = post.comments[i];
                        return ListTile(
                          title: Text(comment.authorName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(comment.content),
                          dense: true,
                        );
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(hintText: 'Add a comment...'),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.send, color: Colors.green),
                        onPressed: () async {
                          if (_commentController.text.trim().isEmpty) return;
                          
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          final authorName = authProvider.user?.name ?? 'Farmer';
                          
                          try {
                            final updatedPost = await _communityService.addComment(
                              post.id,
                              _commentController.text.trim(),
                              authorName,
                            );
                            
                            setState(() {
                              _posts[postIndex] = updatedPost;
                            });
                            
                            setModalState(() {
                              post.comments.clear();
                              post.comments.addAll(updatedPost.comments);
                              _commentController.clear();
                            });
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to add comment')),
                            );
                          }
                        },
                      )
                    ],
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Farmer Community'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: Colors.green))
        : _posts.isEmpty
          ? Center(child: Text('No posts yet. Be the first to share!'))
          : RefreshIndicator(
              onRefresh: _loadPosts,
              child: ListView.builder(
                padding: EdgeInsets.all(8),
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.green.shade100,
                                child: Text(post.authorName[0].toUpperCase(), style: TextStyle(color: Colors.green.shade800)),
                              ),
                              SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(post.authorName, style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}', 
                                    style: TextStyle(color: Colors.grey, fontSize: 12)
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(post.content, style: TextStyle(fontSize: 16)),
                          SizedBox(height: 12),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton.icon(
                                onPressed: () => _toggleLike(post, index),
                                icon: Icon(
                                  post.isLikedByMe ? Icons.thumb_up : Icons.thumb_up_alt_outlined, 
                                  color: post.isLikedByMe ? Colors.green : Colors.grey
                                ),
                                label: Text('${post.likesCount} Likes', style: TextStyle(color: Colors.grey)),
                              ),
                              TextButton.icon(
                                onPressed: () => _showCommentsDialog(post, index),
                                icon: Icon(Icons.comment_outlined, color: Colors.grey),
                                label: Text('${post.comments.length} Comments', style: TextStyle(color: Colors.grey)),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        backgroundColor: Colors.green,
        child: Icon(Icons.edit),
      ),
    );
  }
}
