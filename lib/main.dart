import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple API Demo',
      debugShowCheckedModeBanner: false,
      home: PostScreen(),
    );
  }
}

class PostScreen extends StatefulWidget {
  @override
  _PostScreenState createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  List posts = [];
  bool isLoading = false;
  bool hasError = false;

  // Fetch posts using basic http get request
  Future<void> fetchPosts() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // data is a list of maps
        setState(() {
          posts = data;
          isLoading = false;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  // Custom feature: delete all posts locally
  void deleteAllPosts() {
    if (posts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No posts to delete')),
      );
      return;
    }
    setState(() {
      posts.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('All posts deleted (locally only)')),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchPosts(); // Load data when app starts
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Posts Example')),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: fetchPosts,
              child: Text('Reload Posts'),
            ),
            SizedBox(height: 10),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : hasError
                      ? Center(
                          child: Text('Error loading posts 😕'),
                        )
                      : posts.isEmpty
                          ? Center(child: Text('No posts available'))
                          : ListView.builder(
                              itemCount: posts.length,
                              itemBuilder: (context, index) {
                                Map post = posts[index];
                                return Card(
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      child: Text('${post['id']}'),
                                    ),
                                    title: Text(post['title']),
                                    subtitle: Text(post['body']),
                                  ),
                                );
                              },
                            ),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              icon: Icon(Icons.delete_forever),
              label: Text('Delete All Posts'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              ),
              onPressed: deleteAllPosts,
            ),
          ],
        ),
      ),
    );
  }
}
