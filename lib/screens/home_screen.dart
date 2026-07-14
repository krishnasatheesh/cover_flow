import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import 'add_product_screen.dart';

class HomeScreen extends StatefulWidget {
  final ProductService productService;
  const HomeScreen({super.key, required this.productService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Product> _allProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    widget.productService.productsStream.listen((products) {
      if (mounted) {
        setState(() {
          _allProducts = products;
          _isLoading = false;
        });
      }
    });
    setState(() {
      _allProducts = widget.productService.getCachedProducts();
      _isLoading = _allProducts.isEmpty;
    });
  }

  List<Product> get _filteredProducts {
    if (_searchQuery.isEmpty) return _allProducts;
    return _allProducts
        .where((p) =>
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _openAddScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          productService: widget.productService,
        ),
      ),
    );
  }

  void _openEditScreen(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          productService: widget.productService,
          product: product,
        ),
      ),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Delete Product?',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Remove "${product.name}" from the list?',
          style: const TextStyle(fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'CANCEL',
              style: TextStyle(fontSize: 16, color: AppTheme.textMid),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              minimumSize: Size.zero,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'DELETE',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.productService.deleteProduct(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${product.name}" deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 18, color: AppTheme.textDark),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: const TextStyle(color: AppTheme.textLight),
                prefixIcon: const Icon(Icons.search,
                    color: AppTheme.primary, size: 26),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: AppTheme.textMid),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),

          // Product count
          if (_allProducts.isNotEmpty)
            Container(
              width: double.infinity,
              color: AppTheme.primaryLight,
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Text(
                _searchQuery.isEmpty
                    ? '${_allProducts.length} products'
                    : '${_filteredProducts.length} of ${_allProducts.length} shown',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMid,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          // Product list
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primary),
                  )
                : _filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
                        itemCount: _filteredProducts.length,
                        itemBuilder: (ctx, i) {
                          final product = _filteredProducts[i];
                          return ProductCard(
                            product: product,
                            onEdit: () => _openEditScreen(product),
                            onDelete: () => _deleteProduct(product),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        icon: const Icon(Icons.add, size: 28),
        label: const Text(
          'Add Product',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 80, color: AppTheme.textLight.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No products matching\n"$_searchQuery"'
                : 'No products yet.\nTap + to add one.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 19, color: AppTheme.textLight, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}