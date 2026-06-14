import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Factories',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'serif',
        scaffoldBackgroundColor: const Color(0xFFF5EFE6),
      ),
      home: const FactoriesPage(),
    );
  }
}

// ─── Data Model ───────────────────────────────────────────────────────────────

class Factory {
  final String name;
  final String location;
  final String category;
  final int yearsActive;
  final String capacity;
  final double rating;
  final int moq;

  const Factory({
    required this.name,
    required this.location,
    required this.category,
    required this.yearsActive,
    required this.capacity,
    required this.rating,
    required this.moq,
  });
}

const List<Factory> factories = [
  Factory(
    name: 'Al-Nour Textile Co.',
    location: 'Cairo, Egypt',
    category: 'Textile',
    yearsActive: 12,
    capacity: '5K',
    rating: 4.9,
    moq: 200,
  ),
  Factory(
    name: 'Delta Tech Manufacturing',
    location: 'Alexandria, Egypt',
    category: 'Electronics',
    yearsActive: 8,
    capacity: '3K',
    rating: 4.7,
    moq: 300,
  ),
  Factory(
    name: 'Nile Wood Industries',
    location: 'Giza, Egypt',
    category: 'Furniture',
    yearsActive: 20,
    capacity: '2K',
    rating: 4.8,
    moq: 200,
  ),
  Factory(
    name: 'GreenPack Solutions',
    location: '10th of Ramadan, Egypt',
    category: 'Packaging',
    yearsActive: 6,
    capacity: '8K',
    rating: 4.6,
    moq: 500,
  ),
  Factory(
    name: 'Sphinx Garments',
    location: 'Mansoura, Egypt',
    category: 'Textile',
    yearsActive: 15,
    capacity: '6K',
    rating: 4.8,
    moq: 250,
  ),
  Factory(
    name: 'Horizon Smart Factory',
    location: 'New Cairo, Egypt',
    category: 'Electronics',
    yearsActive: 5,
    capacity: '1.5K',
    rating: 4.5,
    moq: 200,
  ),
];

// ─── Colors ───────────────────────────────────────────────────────────────────

const kNavy = Color(0xFF0D1F3C);
const kNavyLight = Color(0xFF162D52);
const kBeige = Color(0xFFE8DECE);
const kBeigeLight = Color(0xFFF5EFE6);
const kGold = Color(0xFFC8A96E);
const kTextLight = Color(0xFFF0EAE0);

// ─── Main Page ────────────────────────────────────────────────────────────────

class FactoriesPage extends StatefulWidget {
  const FactoriesPage({super.key});

  @override
  State<FactoriesPage> createState() => _FactoriesPageState();
}

class _FactoriesPageState extends State<FactoriesPage> {
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Textile',
    'Electronics',
    'Furniture',
    'Packaging',
  ];

  List<Factory> get _filtered => _selectedFilter == 'All'
      ? factories
      : factories.where((f) => f.category == _selectedFilter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeigeLight,
      body: CustomScrollView(
        slivers: [
          // ── Header Banner ──
          SliverToBoxAdapter(child: _buildHeader()),

          // ── Filter Chips ──
          SliverToBoxAdapter(child: _buildFilters()),

          // ── Grid ──
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    FactoryCard(factory: _filtered[index]),
                childCount: _filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                mainAxisExtent: 230,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: kNavy,
      padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative circle
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: kBeige.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Our Factories',
                style: TextStyle(
                  color: kTextLight,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Trusted manufacturing partners — bulk orders of 200+ units',
                style: TextStyle(
                  color: kBeige.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: kGold,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '50% off when you order 200+ units',
                  style: TextStyle(
                    color: kNavy,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: kBeige,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((filter) {
            final isActive = _selectedFilter == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedFilter = filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? kNavy : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive
                          ? kNavy
                          : kNavy.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isActive ? kTextLight : kNavy,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─── Factory Card ─────────────────────────────────────────────────────────────

class FactoryCard extends StatelessWidget {
  final Factory factory;

  const FactoryCard({super.key, required this.factory});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kNavy.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card Top (navy) ──
          _buildCardTop(),

          // ── Card Body ──
          _buildCardBody(context),
        ],
      ),
    );
  }

  Widget _buildCardTop() {
    return Container(
      width: double.infinity,
      color: kNavy,
      padding: const EdgeInsets.all(16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -15,
            top: -15,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: kBeige.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                factory.name,
                style: const TextStyle(
                  color: kTextLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(Icons.location_on,
                      color: kBeige, size: 13, semanticLabel: 'Location'),
                  const SizedBox(width: 3),
                  Text(
                    factory.location,
                    style: TextStyle(
                      color: kBeige.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kGold.withValues(alpha: 0.4)),
                ),
                child: Text(
                  factory.category,
                  style: const TextStyle(
                    color: kGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardBody(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                    value: '${factory.yearsActive}+', label: 'Years Active'),
                _StatItem(value: factory.capacity, label: 'Capacity/mo'),
                _StatItem(
                    value: factory.rating.toString(), label: 'Rating'),
              ],
            ),

            const SizedBox(height: 10),
            Divider(color: kNavy.withValues(alpha: 0.08), thickness: 0.5),
            const SizedBox(height: 8),

            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: kBeige,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'MOQ: ${factory.moq} units',
                    style: const TextStyle(
                      color: kNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _showContactDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kNavy,
                    foregroundColor: kTextLight,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                  child: const Text('Contact'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          factory.name,
          style: const TextStyle(
              color: kNavy, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogRow(Icons.location_on, factory.location),
            const SizedBox(height: 8),
            _dialogRow(Icons.category, factory.category),
            const SizedBox(height: 8),
            _dialogRow(Icons.inventory_2,
                'Minimum order: ${factory.moq} units'),
            const SizedBox(height: 8),
            _dialogRow(Icons.star, 'Rating: ${factory.rating} / 5.0'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close',
                style: TextStyle(color: kNavy)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: kNavy,
              foregroundColor: kTextLight,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Send Inquiry'),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: kNavy, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style:
                  const TextStyle(fontSize: 14, color: Color(0xFF333333))),
        ),
      ],
    );
  }
}

// ─── Stat Item ────────────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kNavy,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF888888),
          ),
        ),
      ],
    );
  }
}