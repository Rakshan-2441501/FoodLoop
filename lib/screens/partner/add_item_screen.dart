import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _discountedPriceController = TextEditingController(); 
  final _imageUrlController = TextEditingController(text: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c"); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Inventory"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Item Name", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder()),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _originalPriceController,
                      decoration: const InputDecoration(labelText: "Original Price (₹)", border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                     child: TextFormField(
                      controller: _discountedPriceController,
                      decoration: const InputDecoration(labelText: "Discounted (₹)", border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: "Image URL", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                  child: const Text("Add to List"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      
      if (provider.currentUser == null) return;

      final newItem = FoodItem(
        id: '', // ID will be assigned by Firestore
        partnerId: provider.currentUser!.id,
        partnerName: provider.currentUser!.name,
        title: _titleController.text,
        description: _descController.text,
        originalPrice: double.parse(_originalPriceController.text),
        discountedPrice: double.parse(_discountedPriceController.text),
        availableUntil: DateTime.now().add(const Duration(hours: 5)),
        imageUrl: _imageUrlController.text,
        latitude: provider.currentUser!.latitude,
        longitude: provider.currentUser!.longitude,
        category: "General", 
      );

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Adding Item..."), duration: Duration(milliseconds: 500)));

      try {
        await provider.addFoodItem(newItem);
        if (mounted) {
           ScaffoldMessenger.of(context).hideCurrentSnackBar();
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item Added Successfully!")));
           
           if (Navigator.canPop(context)) {
             Navigator.pop(context);
           } else {
             _formKey.currentState!.reset();
             _titleController.clear();
             _descController.clear();
             _originalPriceController.clear();
             _discountedPriceController.clear();
           }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
        }
      }
    }
  }
}
