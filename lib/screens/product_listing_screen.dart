import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../services/product_service.dart';
import '../models/product.dart';
import '../widgets/common_widgets.dart';
import '../providers/product_provider.dart';
import 'package:provider/provider.dart';

class ProductListingScreen extends StatefulWidget {
  final String category;
  const ProductListingScreen({super.key, required this.category});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  late String _selectedCategory;
  bool _gridView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().setCategory(widget.category);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          productProvider.selectedCategory == 'All' ? 'All Products' : productProvider.selectedCategory,
          style: GoogleFonts.cormorantGaramond(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.accent),
        actions: [
          IconButton(
            icon: Icon(_gridView ? Icons.view_list : Icons.grid_view, color: AppColors.accent),
            onPressed: () => setState(() => _gridView = !_gridView),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips
          Container(
            color: AppColors.primary,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: ProductService.categories.map((cat) {
                  final selected = productProvider.selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => productProvider.setCategory(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.accent : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppColors.accent : Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.jost(
                          color: selected ? Colors.white : Colors.white.withOpacity(0.8),
                          fontSize: 13,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: productProvider.productsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                
                final products = snapshot.data ?? [];
                
                return Column(
                  children: [
                    // Count
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${products.length} Products',
                            style: GoogleFonts.jost(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.sort, size: 16, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  'Sort',
                                  style: GoogleFonts.jost(fontSize: 13, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Expanded(
                      child: products.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.inactive.withOpacity(0.5)),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No products found in this category',
                                    style: GoogleFonts.jost(color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: () async {
                                      final result = await productProvider.seedInitialData();
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(result),
                                            backgroundColor: result.startsWith('Success') ? Colors.green : Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text('Add Dummy Products'),
                                  ),
                                ],
                              ),
                            )
                          : _gridView
                              ? GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.72,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                                  itemCount: products.length,
                                  itemBuilder: (_, i) => ProductCard(product: products[i]),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(20),
                                  itemCount: products.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                                  itemBuilder: (_, i) => ProductListItem(product: products[i]),
                                ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
