import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/json_loader.dart';

class MathsFormulaScreen extends StatefulWidget {
  const MathsFormulaScreen({super.key});

  @override
  State<MathsFormulaScreen> createState() => _MathsFormulaScreenState();
}

class _MathsFormulaScreenState extends State<MathsFormulaScreen> with TickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _filteredCategories = [];
  bool _loading = true;
  String? _error;

  late AnimationController _fadeController;
  late AnimationController _listController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _listAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadFormulas();
    _searchCtrl.addListener(() {
      _onSearch(_searchCtrl.text);
    });
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _listController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));
    _listAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _listController, curve: Curves.easeOutBack));
  }

  Future<void> _loadFormulas() async {
    try {
      final data = await JsonLoader.loadJson('assets/data/maths_formula.json');
      if (data == null) throw Exception('Failed to load JSON');

      final categories = <Map<String, dynamic>>[];
      data['maths_formula'].forEach((category, formulas) {
        categories.add({
          'category': category,
          'formulas': List<Map<String, dynamic>>.from(formulas),
        });
      });

      setState(() {
        _categories = categories;
        _filteredCategories = categories;
        _loading = false;
      });

      _fadeController.forward();
      await Future.delayed(const Duration(milliseconds: 200));
      _listController.forward();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onSearch(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      if (q.isEmpty) {
        _filteredCategories = List<Map<String, dynamic>>.from(_categories);
      } else {
        _filteredCategories = _categories
            .map((cat) {
          final filteredFormulas = (cat['formulas'] as List).where((formula) {
            final f = formula['formula'].toString().toLowerCase();
            final e = formula['expression'].toString().toLowerCase();
            return f.contains(q) || e.contains(q);
          }).toList();
          return filteredFormulas.isEmpty ? null : {
            'category': cat['category'],
            'formulas': filteredFormulas,
          };
        })
            .whereType<Map<String, dynamic>>()
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _listController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: _loading
          ? _buildLoadingState()
          : _error != null
          ? _buildErrorState()
          : FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildResultsCount(),
            _buildFormulasList(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xFF43C6AC),
      foregroundColor: Colors.white,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.calculate,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "Math Formulas",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF43C6AC), Color(0xFF191654)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF43C6AC), Color(0xFF191654)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        "Explore ${_categories.length} Formula Categories",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43C6AC).withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0,5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: '🔍 Search formulas or expressions...',
          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600], size: 24),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _searchCtrl.clear();
              _onSearch('');
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildResultsCount() {
    if (_searchCtrl.text.isEmpty) return const SizedBox.shrink();
    final formulaCount = _filteredCategories.fold<int>(0, (sum, cat) => sum + (cat['formulas'] as List).length);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF43C6AC).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "$formulaCount formula${formulaCount == 1 ? '' : 's'} found",
        style: const TextStyle(
          color: Color(0xFF43C6AC),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildFormulasList() {
    if (_filteredCategories.isEmpty) return Expanded(child: _buildEmptyState());
    return Expanded(
      child: AnimatedBuilder(
        animation: _listAnimation,
        builder: (context, _) => Transform.translate(
          offset: Offset(0, 50 * (1 - _listAnimation.value)),
          child: Opacity(
            opacity: _listAnimation.value,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredCategories.length,
              itemBuilder: (context, index) {
                final category = _filteredCategories[index];
                final formulas = category['formulas'] as List<dynamic>;
                return _buildCategoryCard(category['category'], formulas);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String category, List<dynamic> formulas) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0,3))],
      ),
      child: ExpansionTile(
        title: Text(category, style: const TextStyle(fontSize:18, fontWeight: FontWeight.bold, color: Colors.black87)),
        children: formulas.map<Widget>((formula) {
          return ListTile(
            title: Text(formula['formula'] ?? ''),
            subtitle: Text(formula['expression'] ?? ''),
            onTap: () => _showFormulaDetails(formula),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No formulas found',
              style: TextStyle(fontSize:18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
            ),
            const SizedBox(height:8),
            Text('Try adjusting your search terms', style: TextStyle(fontSize: 14, color: Colors.grey[500]), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() => const Center(child: CircularProgressIndicator());

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error ?? 'An unexpected error occurred', style: const TextStyle(fontSize: 16, color: Colors.red), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _showFormulaDetails(Map<String, dynamic> formula) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formula['formula'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text('Expression:\n${formula['expression'] ?? ''}', style: const TextStyle(fontSize: 18)),
            const Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF43C6AC),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text('Close', style: TextStyle(fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
