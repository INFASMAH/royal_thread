import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'products';

  // Stream of all products
  Stream<List<Product>> getProducts() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Stream of products by category
  Stream<List<Product>> getProductsByCategory(String category) {
    if (category == 'All') return getProducts();
    
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Stream of featured products
  Stream<List<Product>> getFeaturedProducts() {
    return _firestore
        .collection(_collection)
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Static list of categories (for UI)
  // Static list of categories (for UI)
  static List<String> get categories => ['All', "Men's Collection", "Women's Collection", 'Accessories', 'Shoes'];

  // --- SEED DATA METHOD ---
  // Run this once to populate your Firestore
  Future<void> seedProducts() async {
    final List<Product> dummyProducts = [
      // Men's
      Product(
        id: 'm1',
        name: 'Printed Shirt & Shorts',
        description: 'A stylish combo of printed shirt and matching shorts, perfect for a casual summer look. Crafted from breathable cotton fabric with vibrant patterns.',
        price: 3999,
        category: "Men's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1602810316693-3667c854239a?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['White', 'Green', 'Blue'],
        rating: 4.3,
        reviews: 89,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'm2',
        name: 'Linen White Pant',
        description: 'Premium linen trousers with a relaxed fit. Ideal for both formal and semi-casual occasions. Breathable fabric keeps you cool all day.',
        price: 4999,
        category: "Men's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['White', 'Beige', 'Navy'],
        rating: 4.6,
        reviews: 134,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'm3',
        name: 'Cotton T-Shirt',
        description: 'Classic 100% cotton t-shirt with a modern slim fit. Versatile wardrobe essential available in multiple colors.',
        price: 2495,
        category: "Men's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?w=400',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: ['Black', 'White', 'Navy', 'Grey'],
        rating: 4.7,
        reviews: 312,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'm4',
        name: 'Special Outfit Combo',
        description: 'Exclusive men\'s combo set featuring a premium jacket, shirt and trousers. A complete look for special occasions.',
        price: 9999,
        category: "Men's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['Navy', 'Charcoal', 'Brown'],
        rating: 4.8,
        reviews: 67,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      // Women's
      Product(
        id: 'w1',
        name: 'Denim Half Button',
        description: 'Trendy denim half-button dress with a flattering silhouette. Perfect for casual outings or weekend brunches.',
        price: 2499,
        category: "Women's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['Blue', 'Light Blue', 'Dark Blue'],
        rating: 4.4,
        reviews: 198,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'w2',
        name: 'Denim Combo Set',
        description: 'Matching denim jacket and jeans combo. A timeless fashion statement with premium denim quality.',
        price: 6999,
        category: "Women's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['Blue', 'Black', 'White'],
        rating: 4.5,
        reviews: 156,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'w3',
        name: 'Girls Office Dress',
        description: 'Elegant office dress with a sophisticated cut. Made from premium fabric that keeps you looking professional all day.',
        price: 4999,
        category: "Women's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['Navy', 'Black', 'Grey', 'Maroon'],
        rating: 4.9,
        reviews: 243,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'w4',
        name: 'Night Out Dress',
        description: 'Show-stopping evening dress perfect for parties and special occasions. Luxurious fabric with an elegant drape.',
        price: 3499,
        category: "Women's Collection",
        imageUrl: 'https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=400',
        sizes: ['S', 'M', 'L'],
        colors: ['Black', 'Red', 'Gold', 'Navy'],
        rating: 4.7,
        reviews: 178,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      // Accessories
      Product(
        id: 'a1',
        name: 'Unisex Cap',
        description: 'Stylish unisex cap suitable for both men and women. Adjustable strap for a perfect fit.',
        price: 899,
        category: 'Accessories',
        imageUrl: 'https://images.unsplash.com/photo-1588850561407-ed78c282e89b?w=400',
        sizes: ['Free Size'],
        colors: ['Black', 'White', 'Navy', 'Red'],
        rating: 4.2,
        reviews: 89,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'a2',
        name: 'Premium Belt',
        description: 'Genuine leather belt with a classic buckle. Durable construction for everyday use.',
        price: 1499,
        category: 'Accessories',
        imageUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: ['Brown', 'Black', 'Tan'],
        rating: 4.4,
        reviews: 112,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'a3',
        name: 'Black Sunglasses',
        description: 'UV400 protected sunglasses with a sleek black frame. Timeless design that suits all face shapes.',
        price: 1299,
        category: 'Accessories',
        imageUrl: 'https://images.unsplash.com/photo-1473496169904-658ba7574b0d?w=400',
        sizes: ['Free Size'],
        colors: ['Black', 'Brown', 'Gold'],
        rating: 4.3,
        reviews: 201,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 'a4',
        name: 'Office Watch',
        description: 'Sophisticated timepiece with a minimalist dial. Perfect for professional settings with a genuine leather strap.',
        price: 1399,
        category: 'Accessories',
        imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400',
        sizes: ['Free Size'],
        colors: ['Black', 'Brown', 'Silver'],
        rating: 4.6,
        reviews: 178,
        createdAt: DateTime.now(),
      ),
      // Shoes
      Product(
        id: 's1',
        name: 'Casual Shoe',
        description: 'Comfortable everyday casual shoes with cushioned insole. Perfect for long walks and daily wear.',
        price: 1899,
        category: 'Shoes',
        imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
        sizes: ['7', '8', '9', '10', '11'],
        colors: ['White', 'Black', 'Grey'],
        rating: 4.4,
        reviews: 267,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 's2',
        name: 'White Travelling Shoe',
        description: 'Lightweight travel-friendly shoes with superior grip. Built for all terrains and extended wear.',
        price: 3999,
        category: 'Shoes',
        imageUrl: 'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=400',
        sizes: ['7', '8', '9', '10', '11'],
        colors: ['White', 'Off-White'],
        rating: 4.5,
        reviews: 143,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 's3',
        name: 'Trending Casual Shoe',
        description: 'On-trend sneakers with a chunky sole. The perfect blend of style and comfort for fashion-forward individuals.',
        price: 4999,
        category: 'Shoes',
        imageUrl: 'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=400',
        sizes: ['7', '8', '9', '10', '11'],
        colors: ['Black', 'White', 'Red'],
        rating: 4.7,
        reviews: 89,
        createdAt: DateTime.now(),
      ),
      Product(
        id: 's4',
        name: 'Casual Sleeper',
        description: 'Comfortable slip-on sandals for home and casual outings. Soft cushioned footbed for all-day comfort.',
        price: 2499,
        category: 'Shoes',
        imageUrl: 'https://images.unsplash.com/photo-1603808033192-082d6919d3e1?w=400',
        sizes: ['7', '8', '9', '10'],
        colors: ['Brown', 'Black', 'Navy'],
        rating: 4.3,
        reviews: 156,
        createdAt: DateTime.now(),
      ),
    ];

    final batch = _firestore.batch();
    for (var p in dummyProducts) {
      final docRef = _firestore.collection(_collection).doc(p.id);
      batch.set(docRef, p.toMap());
    }
    await batch.commit();
  }
}
