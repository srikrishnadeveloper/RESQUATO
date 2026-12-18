import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:my_flutter_app/screens/fuel_delivery_page.dart';
import 'package:my_flutter_app/screens/road_service_page.dart'; // Import RoadServicePage
import 'package:my_flutter_app/screens/book_service_page.dart'; // Import BookServicePage
import 'package:my_flutter_app/screens/chatbot_page.dart'; // Import ChatbotPage
import 'package:my_flutter_app/screens/status_page.dart'; // Import StatusPage
import 'package:my_flutter_app/screens/login_page.dart'; // Import LoginPage
import 'package:my_flutter_app/theme.dart';
import 'dart:async';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure bindings are initialized

  // Load Supabase configuration from compile-time environment variables.
  // RESQUATO_DEMO is an explicit screenshot/review mode and must never be
  // enabled for production builds.
  const demoMode = String.fromEnvironment('RESQUATO_DEMO') == 'true';
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  if (!demoMode) {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
        'Supabase configuration is missing. Please set SUPABASE_URL and SUPABASE_ANON_KEY environment variables.',
      );
    }

    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RESQUATO',
      theme: buildResqTheme(),
      home: const LoginPage(), // Start with LoginPage
      routes: {'/login': (context) => const LoginPage()},
    );
  }
}

class MainNavigation extends StatefulWidget {
  final String username; // Add username as a parameter

  const MainNavigation({super.key, required this.username});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      FuelDeliveryPage(
        username: widget.username,
        onRequestSubmitted: _openStatus,
      ),
      RoadServicePage(
        username: widget.username,
        onRequestSubmitted: _openStatus,
      ),
      BookServicePage(
        username: widget.username,
        onRequestSubmitted: _openStatus,
      ),
      const ChatbotPage(),
      StatusPage(username: widget.username),
    ];
  }

  void _openStatus() {
    _onTabTapped(4);
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final useRail = width >= 760 || (width >= 620 && size.height < 520);
    final extendedRail = width >= 1080;

    return Scaffold(
      body: Row(
        children: [
          if (useRail) ...[
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabTapped,
              extended: extendedRail,
              minExtendedWidth: 178,
              backgroundColor: ResqColors.card,
              selectedIconTheme: const IconThemeData(color: ResqColors.rescue),
              unselectedIconTheme: const IconThemeData(color: ResqColors.muted),
              selectedLabelTextStyle: const TextStyle(
                color: ResqColors.rescue,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: ResqColors.muted,
                fontWeight: FontWeight.w600,
              ),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child:
                    extendedRail
                        ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: ResqColors.rescue,
                              child: Icon(
                                Icons.car_repair,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                            SizedBox(width: 9),
                            Text(
                              'RESQUATO',
                              style: TextStyle(
                                color: ResqColors.ink,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        )
                        : const CircleAvatar(
                          radius: 18,
                          backgroundColor: ResqColors.rescue,
                          child: Icon(
                            Icons.car_repair,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.local_gas_station_outlined),
                  selectedIcon: Icon(Icons.local_gas_station),
                  label: Text('Fuel'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.car_repair_outlined),
                  selectedIcon: Icon(Icons.car_repair),
                  label: Text('Roadside'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.book_outlined),
                  selectedIcon: Icon(Icons.book),
                  label: Text('Booking'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat),
                  label: Text('Chat'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.info_outline),
                  selectedIcon: Icon(Icons.info),
                  label: Text('Status'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, color: Color(0xFFE2D6C5)),
          ],
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar:
          useRail
              ? null
              : BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
                selectedItemColor: ResqColors.rescue,
                unselectedItemColor: ResqColors.muted,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.local_gas_station),
                    label: 'Fuel',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.car_repair),
                    label: 'Roadside',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.book),
                    label: 'Booking',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.chat),
                    label: 'Chat',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.info),
                    label: 'Status',
                  ),
                ],
              ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('This is the $title page.')),
    );
  }
}
