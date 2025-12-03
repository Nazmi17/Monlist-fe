// lib/features/home/presentation/pages/main_navigation_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:custom_navigation_bar/custom_navigation_bar.dart';
import '../../../task/presentation/pages/task_list_page.dart';
import '../../../folder/presentation/pages/folder_list_page.dart';
import '../../../share/presentation/pages/share_page.dart';
import '../../../../core/services/api_service.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const TaskListPage(),
      const FolderListPage(),
      // Provide ApiService to SharePage
      Provider<ApiService>.value(
        value: Provider.of<ApiService>(context, listen: false),
        child: const SharePage(),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: _pages[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add task/folder based on current page
          if (_currentIndex == 0) {
            // Add Task
            Navigator.pushNamed(context, '/add-task');
          } else if (_currentIndex == 1) {
            // Add Folder
            Navigator.pushNamed(context, '/add-folder');
          }
        },
        backgroundColor: const Color(0xFF8875FF),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 32,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1D1D1D),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: CustomNavigationBar(
              iconSize: 28,
              selectedColor: const Color(0xFF8875FF),
              strokeColor: const Color(0xFF8875FF),
              unSelectedColor: Colors.grey[600]!,
              backgroundColor: Colors.transparent,
              borderRadius: const Radius.circular(12),
              blurEffect: false,
              opacity: 1,
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: [
                CustomNavigationBarItem(
                  icon: const Icon(Icons.folder_outlined),
                  title: const Text(
                    'Folder',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                CustomNavigationBarItem(
                  icon: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8875FF).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.checklist,
                      color: Color(0xFF8875FF),
                    ),
                  ),
                  title: const SizedBox.shrink(),
                ),
                CustomNavigationBarItem(
                  icon: const Icon(Icons.share_outlined),
                  title: const Text(
                    'Share',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}
}