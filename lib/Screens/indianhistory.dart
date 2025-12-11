import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import '../services/json_loader.dart';

class IndianHistoryScreen extends StatefulWidget {
  const IndianHistoryScreen({super.key});

  @override
  State<IndianHistoryScreen> createState() => _IndianHistoryScreenState();
}

class _IndianHistoryScreenState extends State<IndianHistoryScreen> with TickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _eras = [];
  List<Map<String, dynamic>> _filteredEras = [];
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
    _loadHistory();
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

  Future<void> _loadHistory() async {
    try {
      final json = await JsonLoader.loadJson('assets/data/history.json');
      if (json == null) throw Exception('Failed to load JSON');

      final eras = <Map<String, dynamic>>[];
      json['Indian_History'].forEach((eraName, content) {
        eras.add({
          'era': eraName,
          'details': content,
        });
      });

      setState(() {
        _eras = eras;
        _filteredEras = eras;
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
    if (q.isEmpty) {
      setState(() {
        _filteredEras = List<Map<String, dynamic>>.from(_eras);
      });
      return;
    }

    final filtered = _eras.where((era) {
      final details = era['details'] as Map<String, dynamic>;

      bool match = false;
      // Check dates_kings
      final datesKings = (details['dates_kings'] ?? []) as List<dynamic>;
      if (datesKings.any((item) => item.values.any((v) => v.toString().toLowerCase().contains(q)))) match = true;

      // Check battles
      final battles = (details['battles'] ?? []) as List<dynamic>;
      if (!match && battles.any((item) => item.values.any((v) => v.toString().toLowerCase().contains(q)))) match = true;

      // Check policies
      final policies = (details['policies'] ?? []) as List<dynamic>;
      if (!match && policies.any((item) => item.values.any((v) => v.toString().toLowerCase().contains(q)))) match = true;

      // Check culture / other keys if present
      final otherKeys = details.keys.where((k) => !['dates_kings', 'battles', 'policies'].contains(k));
      for (final key in otherKeys) {
        final items = (details[key] as List<dynamic>?);
        if (!match && items != null && items.any((item) => item.toString().toLowerCase().contains(q))) {
          match = true;
          break;
        }
      }

      return era['era'].toString().toLowerCase().contains(q) || match;
    }).toList();

    setState(() {
      _filteredEras = filtered;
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
            _buildEraList(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF43C6AC),
      foregroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.history_edu,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "Indian History",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF43C6AC), Color(0xFF191654)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF43C6AC), Color(0xFF191654)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Text(
        "Explore ${_eras.length} Historical Eras",
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFF43C6AC).withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: '🔍 Search eras, kings, battles or policies...',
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
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildResultsCount() {
    if (_searchCtrl.text.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF43C6AC).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "${_filteredEras.length} era${_filteredEras.length == 1 ? '' : 's'} found",
        style: const TextStyle(color: Color(0xFF43C6AC), fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  Widget _buildEraList() {
    if (_filteredEras.isEmpty) {
      return Expanded(child: _buildEmptyState());
    }
    return Expanded(
      child: AnimatedBuilder(
        animation: _listAnimation,
        builder: (context, _) => Transform.translate(
          offset: Offset(0, 50 * (1 - _listAnimation.value)),
          child: Opacity(
            opacity: _listAnimation.value,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredEras.length,
              itemBuilder: (context, index) {
                final era = _filteredEras[index];
                return _buildEraCard(era);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEraCard(Map<String, dynamic> era) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ExpansionTile(
        title: Text(era['era'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        children: _buildEraDetails(era['details'] as Map<String, dynamic>),
      ),
    );
  }

  List<Widget> _buildEraDetails(Map<String, dynamic> details) {
    final widgets = <Widget>[];

    for (final section in details.entries) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(section.key.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      );

      final List items = section.value as List<dynamic>;

      for (final item in items) {
        final text = item is Map ? item.values.join(' - ') : item.toString();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87)),
          ),
        );
      }
    }

    return widgets;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_edu, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No matching results found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600])),
            const SizedBox(height: 8),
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
}
