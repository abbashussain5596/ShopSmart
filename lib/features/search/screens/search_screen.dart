import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';
import '../../products/models/product_model.dart';
import '../repository/search_repository.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final SearchRepository _searchRepository = SearchRepository();
  final TextEditingController _searchController = TextEditingController();

  // 1️⃣ The input stream — every keystroke pushes a value here
  final _searchSubject = BehaviorSubject<String>();

  // 2️⃣ The output stream — transformed with RxDart operators
  late final Stream<List<ProductModel>> _resultsStream;

  StreamSubscription? _subscription;
  List<ProductModel> _results = [];
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _setupSearchStream();
  }

  void _setupSearchStream() {
    _resultsStream = _searchSubject
        .debounceTime(const Duration(milliseconds: 400)) // ⏳ wait for pause
        .distinct()                          // 🔁 skip duplicates
        .switchMap((query) {                             // 🔀 cancel old, use latest
      if (query.trim().isEmpty) {
        return Stream.value(<ProductModel>[]);
      }
      return Stream.fromFuture(_searchRepository.search(query));
    });

    _subscription = _resultsStream.listen(
          (results) {
        setState(() {
          _results = results;
          _isLoading = false;
          _error = '';
        });
      },
      onError: (error) {
        setState(() {
          _error = error.toString();
          _isLoading = false;
        });
      },
    );
  }

  void _onSearchChanged(String query) {
    setState(() => _isLoading = query.trim().isNotEmpty);
    _searchSubject.add(query); // push to stream
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchSubject.close();  // always close streams!
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),

          // Results
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    // Initial empty state
    if (_searchSubject.valueOrNull == null ||
        _searchSubject.value.trim().isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Type to search products',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Loading
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error
    if (_error.isNotEmpty) {
      return Center(
        child: Text(
          _error,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    // Empty results
    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No results for "${_searchController.text}"',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Results list
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final product = _results[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Colors.deepPurple.withOpacity(0.1),
            child: Text(
              product.category[0],
              style: const TextStyle(color: Colors.deepPurple),
            ),
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(product.category),
          trailing: Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.deepPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}