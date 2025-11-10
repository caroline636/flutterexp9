import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Update App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ProductUpdateScreen(),
    );
  }
}

class ProductUpdateScreen extends StatefulWidget {
  const ProductUpdateScreen({super.key});

  @override
  State<ProductUpdateScreen> createState() => _ProductUpdateScreenState();
}

class _ProductUpdateScreenState extends State<ProductUpdateScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
 
  String? _currentProductId;
  bool _productFound = false;
  Map<String, dynamic>? _currentProduct;

  Future<void> _searchProduct() async {
    String productName = _nameController.text.trim();
    if (productName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a product name')),
      );
      return;
    }

    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('name', isEqualTo: productName)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        var product = querySnapshot.docs.first;
        setState(() {
          _currentProductId = product.id;
          _currentProduct = product.data() as Map<String, dynamic>;
          _quantityController.text = _currentProduct!['quantity'].toString();
          _priceController.text = _currentProduct!['price'].toString();
          _productFound = true;
        });
      } else {
        setState(() {
          _productFound = false;
          _currentProductId = null;
          _currentProduct = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product not found')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> _updateProduct() async {
    if (!_productFound || _currentProductId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please search for a product first')),
      );
      return;
    }

    try {
      int newQuantity = int.parse(_quantityController.text);
      double newPrice = double.parse(_priceController.text);

      await FirebaseFirestore.instance
          .collection('products')
          .doc(_currentProductId)
          .update({
        'quantity': newQuantity,
        'price': newPrice,
      });

      // Update the current product data
      setState(() {
        _currentProduct = {
          'name': _nameController.text,
          'quantity': newQuantity,
          'price': newPrice,
        };
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating product: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Update'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _searchProduct,
              child: const Text('Search'),
            ),
            if (_productFound) ...[
              const SizedBox(height: 24),
              TextField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'New Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'New Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _updateProduct,
                child: const Text('Update'),
              ),
            ],
            if (_currentProduct != null) ...[
              const SizedBox(height: 32),
              const Divider(),
              const Text(
                'Current Product Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Name: ${_currentProduct!['name']}'),
                      const SizedBox(height: 8),
                      Text('Quantity: ${_currentProduct!['quantity']}'),
                      const SizedBox(height: 8),
                      Text('Price: \$${_currentProduct!['price']}'),
                    ],
                  )
  }
  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}
