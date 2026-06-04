import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'contract.dart';

class CreateOrderPage extends StatefulWidget {
  static const routeName = '/create-order';

  const CreateOrderPage({super.key});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController =
      TextEditingController();
  final TextEditingController _phoneController =
      TextEditingController();
  final TextEditingController _anotherPhoneController =
      TextEditingController();
  final TextEditingController _locationController =
      TextEditingController();
  final TextEditingController _cityController =
      TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(text: '100');
  final TextEditingController _notesController =
      TextEditingController();

  String? selectedProductType;
  String? selectedMaterial;
  String? selectedSize;

  final List<String> selectedColors = [];

  final List<String> productTypes = [
    'T-Shirt',
    'Hoodie',
    'Bag',
    'Jeans',
    'Dress',
  ];

  final List<String> materials = [
    'Cotton',
    'Linen',
    'Polyester',
    'Leather',
  ];

  final List<String> sizes = [
    'S',
    'M',
    'L',
    'XL',
  ];

  final List<Map<String, dynamic>> colors = [
    {'name': 'Black', 'color': Colors.black},
    {'name': 'White', 'color': Colors.white},
    {'name': 'Blue', 'color': Colors.blue},
    {'name': 'Red', 'color': Colors.red},
    {'name': 'Green', 'color': Colors.green},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,

      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        title: const Text(
          'Create Order',
          style: TextStyle(
            fontFamily: 'Lobster',
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              /// Contact Information
              _buildSectionTitle('Contact Information'),

              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                hint: 'Enter your full name',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'Enter phone number',
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _anotherPhoneController,
                label: 'Another Phone Number',
                hint: 'Optional',
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 28),

              /// Location
              _buildSectionTitle('Shipping Address'),

              _buildTextField(
                controller: _locationController,
                label: 'Location',
                hint: 'Enter your address',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _cityController,
                label: 'City',
                hint: 'Enter city',
              ),

              const SizedBox(height: 28),

              /// Order Details
              _buildSectionTitle('Order Details'),

              _buildDropdown(
                value: selectedProductType,
                label: 'Product Type',
                items: productTypes,
                onChanged: (value) {
                  setState(() {
                    selectedProductType = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _quantityController,
                label: 'Quantity',
                hint: 'Enter quantity',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              _buildDropdown(
                value: selectedMaterial,
                label: 'Material',
                items: materials,
                onChanged: (value) {
                  setState(() {
                    selectedMaterial = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              _buildDropdown(
                value: selectedSize,
                label: 'Size',
                items: sizes,
                onChanged: (value) {
                  setState(() {
                    selectedSize = value;
                  });
                },
              ),

              const SizedBox(height: 24),

              /// Colors
              const Text(
                'Select Colors',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 14,

                children: colors.map((item) {
                  final isSelected =
                      selectedColors.contains(item['name']);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedColors.remove(item['name']);
                        } else {
                          selectedColors.add(item['name']);
                        }
                      });
                    },

                    child: Container(
                      width: 42,
                      height: 42,

                      decoration: BoxDecoration(
                        color: item['color'],
                        shape: BoxShape.circle,

                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : Colors.grey.shade300,
                          width: 3,
                        ),
                      ),

                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              /// Notes
              _buildSectionTitle('Additional Notes'),

              TextFormField(
                controller: _notesController,
                maxLines: 5,

                decoration: InputDecoration(
                  hintText: 'Write any additional details...',
                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// Submit Button
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {

                      Navigator.push(
                           context,
                              MaterialPageRoute(
                              builder: (context) => const ContractPage(),
                      ),
                      );
                }
                    },
                     
                        

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    padding: const EdgeInsets.symmetric(vertical: 18),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),

                  child: const Text(
                    'Submit Order',
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: 'Lobster',
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Text(
        title,

        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,

      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label is required';
        }
        return null;
      },

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String label,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        labelText: label,

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),

      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),

      onChanged: onChanged,

      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }
} 