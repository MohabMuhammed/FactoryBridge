import 'package:flutter/material.dart';

class ContractPage extends StatelessWidget {
  const ContractPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contract Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            /// Contract Header
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Contract #FB-2026-001',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Chip(
                      label: Text('Pending'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// Factory Information
            _sectionCard(
              title: 'Factory Information',
              icon: Icons.factory,
              child: const Column(
                children: [
                  ListTile(
                    title: Text('Elite Fashion Factory'),
                    subtitle: Text('Factory Name'),
                  ),
                  ListTile(
                    title: Text('Ahmed Samy'),
                    subtitle: Text('Owner Name'),
                  ),
                  ListTile(
                    title: Text('+20 100 123 4567'),
                    subtitle: Text('Phone Number'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Brand Information
            _sectionCard(
              title: 'Brand Information',
              icon: Icons.store,
              child: const Column(
                children: [
                  ListTile(
                    title: Text('Brand Co.'),
                    subtitle: Text('Brand Name'),
                  ),
                  ListTile(
                    title: Text('Omar Hassan'),
                    subtitle: Text('Representative'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Order Details
            _sectionCard(
              title: 'Order Details',
              icon: Icons.inventory_2_outlined,
              child: const Column(
                children: [
                  ListTile(
                    title: Text('T-Shirts'),
                    subtitle: Text('Product Type'),
                  ),
                  ListTile(
                    title: Text('500 Pieces'),
                    subtitle: Text('Quantity'),
                  ),
                  ListTile(
                    title: Text('Cotton 100%'),
                    subtitle: Text('Material'),
                  ),
                  ListTile(
                    title: Text('Black, White'),
                    subtitle: Text('Colors'),
                  ),
                  ListTile(
                    title: Text('15 Days'),
                    subtitle: Text('Manufacturing Time'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Payment
            _sectionCard(
              title: 'Payment Details',
              icon: Icons.payments,
              child: const Column(
                children: [
                  ListTile(
                    title: Text('\$5000'),
                    subtitle: Text('Total Price'),
                  ),
                  ListTile(
                    title: Text('\$1500'),
                    subtitle: Text('Deposit'),
                  ),
                  ListTile(
                    title: Text('\$3500'),
                    subtitle: Text('Remaining Amount'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Terms
            _sectionCard(
              title: 'Terms & Conditions',
              icon: Icons.gavel,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Factory must deliver on agreed date.'),
                  SizedBox(height: 8),
                  Text('• Brand must complete payments on time.'),
                  SizedBox(height: 8),
                  Text('• Any modifications require approval from both parties.'),
                  SizedBox(height: 8),
                  Text('• Contract cancellation must be documented.'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// Buttons
            Row(
              children: [

                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Reject'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Accept Contract'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  static Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            child,
          ],
        ),
      ),
    );
  }
}