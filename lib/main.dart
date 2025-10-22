import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Demo',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => PostListScreen(),
        '/details': (context) => PostDetailsScreen(),
        '/submit': (context) => SubmitPostScreen(),
        '/currency': (context) => CurrencyScreen(),
      },
    );
  }
}

class PostListScreen extends StatefulWidget {
  @override
  _PostListScreenState createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  List posts = [];
  bool isLoading = true;
  bool hasError = false;

  Future<void> fetchPosts() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      final data = jsonDecode(response.body);
      setState(() {
        posts = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  void deleteAllPosts() {
    setState(() {
      posts.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('All posts deleted locally')),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Posts'),
        elevation: 4,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : hasError
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 50),
                        SizedBox(height: 10),
                        Text('Error loading posts'),
                        ElevatedButton(
                            onPressed: fetchPosts, child: Text('Retry'))
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            final post = posts[index];
                            return Container(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                title: Text(
                                  post['title'],
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.indigo.shade900),
                                ),
                                subtitle: Text(
                                  post['body'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () {
                                  Navigator.pushNamed(context, '/details',
                                      arguments: post);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.delete_outline),
                          label: Text('Delete All Posts'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade200,
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: deleteAllPosts,
                        ),
                      ),
                    ],
                  ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'submit',
            backgroundColor: Colors.indigo,
            child: Icon(Icons.post_add),
            onPressed: () => Navigator.pushNamed(context, '/submit'),
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'currency',
            backgroundColor: Colors.green.shade600,
            child: Icon(Icons.monetization_on),
            onPressed: () => Navigator.pushNamed(context, '/currency'),
          ),
        ],
      ),
    );
  }
}

class PostDetailsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final post = ModalRoute.of(context)!.settings.arguments as Map;
    return Scaffold(
      appBar: AppBar(title: Text('Post Details')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 3,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post['title'],
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text(post['body']),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubmitPostScreen extends StatefulWidget {
  @override
  _SubmitPostScreenState createState() => _SubmitPostScreenState();
}

class _SubmitPostScreenState extends State<SubmitPostScreen> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  Future<void> submitPost() async {
    final title = titleController.text.trim();
    final body = bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Title and Body cannot be empty')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://reqres.in/api/posts'),
        body: {'title': title, 'body': body},
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Post submitted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Failed to submit post. Status: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Submit Post')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.indigo.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                  controller: titleController,
                  decoration: InputDecoration(labelText: 'Title')),
              TextField(
                  controller: bodyController,
                  decoration: InputDecoration(labelText: 'Body')),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: submitPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48),
                ),
                child: Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurrencyScreen extends StatefulWidget {
  @override
  _CurrencyScreenState createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final dateController = TextEditingController();
  final codeController = TextEditingController();
  List currencies = [];

  Future<void> fetchRates() async {
    final date = dateController.text;
    final code = codeController.text;
    final url = code.toLowerCase() == 'all'
        ? 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/all/$date/'
        : 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/$code/$date/';
    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);
    setState(() {
      currencies = data is List ? data : [data];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Currency Rates')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                  controller: dateController,
                  decoration: InputDecoration(labelText: 'Date (YYYY-MM-DD)')),
              TextField(
                  controller: codeController,
                  decoration: InputDecoration(
                      labelText: 'Currency Code (USD, RUB, all)')),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: fetchRates,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text('Fetch Rates'),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final item = currencies[index];
                    return Card(
                      elevation: 2,
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: ListTile(
                        title: Text('${item['CcyNm_RU']} (${item['Ccy']})'),
                        subtitle: Text('Rate: ${item['Rate']} UZS'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
