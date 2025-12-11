import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pk_to_gk/Screens/abbreviations.dart';
import 'package:pk_to_gk/Screens/airports_screen.dart';
import 'package:pk_to_gk/Screens/articles_screen.dart';
import 'package:pk_to_gk/Screens/books_authors.dart';
import 'package:pk_to_gk/Screens/dams_screen.dart';
import 'package:pk_to_gk/Screens/dance_screen.dart';
//import 'package:pk_to_gk/Screens/first%20in%20india.dart';
import 'package:pk_to_gk/Screens/firsts_superlatives_india.dart';
import 'package:pk_to_gk/Screens/heritage_sites.dart';
import 'package:pk_to_gk/Screens/highwaysNHAI.dart';
import 'package:pk_to_gk/Screens/important_day_screen.dart';
import 'package:pk_to_gk/Screens/indianhistory.dart';
import 'package:pk_to_gk/Screens/maths_formula.dart';
import 'package:pk_to_gk/Screens/mountains.dart';
import 'package:pk_to_gk/Screens/power_plants_screen.dart';
import 'package:pk_to_gk/Screens/rivers_screen.dart';
import 'package:pk_to_gk/Screens/sea_ports_screen.dart';
import 'package:pk_to_gk/Screens/temples_screen.dart';
import 'package:pk_to_gk/Screens/tiger_reserves.dart';
import 'package:pk_to_gk/Screens/national_games_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  String query = "";
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final List<Map<String, dynamic>> categories = const [
    //{"title": "First in India", "icon": Icons.map_outlined, "screen": FirstsSuperlativesIndiaScreen(), "color": Color(0xFF00B894)},


    {"title": "Abbreviations", "icon": Icons.text_fields_outlined, "screen": AbbreviationsScreen(), "color": Color(0xFF00B894)},
    {"title": "Articles of Constitution", "icon": Icons.book_online_outlined, "screen": ArticlesScreen(), "color": Color(0xFF0984E3)},

    {"title": "Airports", "icon": Icons.flight_takeoff, "screen": AirportScreen(), "color": Color(0xFF667EEA)},
    {"title": "Important Days", "icon": Icons.event_available_outlined, "screen": ImportantDaysScreen(), "color": Color(0xFFFF7675)},
    {"title": "Maths Formulas", "icon": Icons.calculate_outlined, "screen": MathsFormulaScreen(), "color": Color(0xFFFFC312)},
    {"title": "Books & Authors", "icon": Icons.menu_book_outlined, "screen": BooksAuthorsScreen(), "color": Color(0xFF6C5CE7)},
    {"title": "Mountains", "icon": Icons.landscape_outlined, "screen": MountainsScreen(), "color": Color(0xFF4ECDC4)},
    {"title": "Rivers", "icon": Icons.waves_outlined, "screen": RiversScreen(), "color": Color(0xFF45B7D1)},
    {"title": "Dams", "icon": Icons.water_outlined, "screen": DamsScreen(), "color": Color(0xFF74B9FF)},
    {"title": "Power Plants", "icon": Icons.factory_outlined, "screen": PowerPlantsScreen(), "color": Color(0xFF0984E3)},
    {"title": "Sea Ports", "icon": Icons.anchor_outlined, "screen": SeaPortsScreen(), "color": Color(0xFF00B894)},
    {"title": "Highways (NHAI)", "icon": Icons.directions_car_filled_outlined, "screen": HighwaysNHAI(), "color": Color(0xFFFFA502)},
    {"title": "Temples", "icon": Icons.temple_hindu_outlined, "screen": TemplesScreen(), "color": Color(0xFFFD79A8)},
    {"title": "Heritage Sites", "icon": Icons.account_balance_outlined, "screen": HeritageSitesScreen(), "color": Color(0xFFE17055)},
    {"title": "Dance Forms", "icon": Icons.music_note_outlined, "screen": DanceScreen(), "color": Color(0xFF00CEC9)},
    {"title": "Tiger Reserves", "icon": Icons.pets_outlined, "screen": TigerReservesScreen(), "color": Color(0xFF55EFC4)},
    {"title": "National Games", "icon": Icons.sports_soccer_outlined, "screen": NationalGamesScreen(), "color": Color(0xFFFF6B6B)},
     {"title": "Indian History", "icon": Icons.history_edu, "screen": IndianHistoryScreen(), "color": Color(0xFF6C5CE7)},

  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _scaleController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut));

    _fadeController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = categories.where((cat) => cat["title"].toString().toLowerCase().contains(query.toLowerCase())).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8))],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text("📘", style: TextStyle(fontSize: 24)),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Academic GK",
                                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                                    Text("Learn GK in a smarter way", style: TextStyle(fontSize: 16, color: Colors.white70)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          decoration: InputDecoration(
                            hintText: "🔍 Search categories...",
                            hintStyle: TextStyle(color: Colors.grey[600]),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) => setState(() => query = value),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredCategories.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        final category = filteredCategories[index];
                        return _buildCategoryCard(category);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> category) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, _) => category["screen"],
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
                    .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: category["color"].withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
            BoxShadow(color: Colors.white.withOpacity(0.8), blurRadius: 8, offset: const Offset(-2, -2)),
          ],
          border: Border.all(color: category["color"].withOpacity(0.2), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [category["color"].withOpacity(0.1), category["color"].withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category["icon"], size: 36, color: category["color"]),
            ),
            const SizedBox(height: 16),
            Text(
              category["title"],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            Container(
              margin: const EdgeInsets.only(top: 8),
              height: 2,
              width: 30,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [category["color"].withOpacity(0.6), category["color"].withOpacity(0.2)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
