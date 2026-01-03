import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';

/// Profile view page matching the design
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  // Mock user data - in real app, get from auth state or API
  final String _userName = 'Alex Johnson';
  final String _userTitle = 'Intermediate Python Developer';
  final int _level = 15;
  final int _skillsMastered = 12;
  final int _activeCourses = 3;
  final int _weeksStreak = 85;
  final int _newAchievements = 3;

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1E293B);
    const lightGray = Color(0xFF9CA3AF);
    const backgroundColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.share, color: darkGray),
          onPressed: () {
            // TODO: Share profile
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: darkGray,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: darkGray),
            onPressed: () {
              // TODO: Open settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Profile Picture and Info
            _buildProfileHeader(primaryGreen, darkGray, lightGray),
            
            const SizedBox(height: 32),
            
            // Overview Section
            _buildOverviewSection(primaryGreen, darkGray, lightGray),
            
            const SizedBox(height: 24),
            
            // My Achievements Card
            _buildAchievementsCard(primaryGreen, darkGray, lightGray),
            
            const SizedBox(height: 12),
            
            // Learning History Card
            _buildLearningHistoryCard(primaryGreen, darkGray, lightGray),
            
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(primaryGreen, lightGray),
    );
  }

  Widget _buildProfileHeader(Color primaryGreen, Color darkGray, Color lightGray) {
    return Column(
      children: [
        // Profile Picture with Level Badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: Container(
                  color: primaryGreen.withOpacity(0.1),
                  child: const Icon(
                    Icons.person,
                    size: 60,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ),
            // Level Badge
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Text(
                  'Lv$_level',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // User Name
        Text(
          _userName,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: darkGray,
          ),
        ),
        const SizedBox(height: 4),
        
        // User Title
        Text(
          _userTitle,
          style: TextStyle(
            fontSize: 14,
            color: lightGray,
          ),
        ),
        const SizedBox(height: 16),
        
        // Edit Profile Button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Navigate to edit profile
          },
          icon: const Icon(Icons.edit, size: 18),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewSection(Color primaryGreen, Color darkGray, Color lightGray) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGray,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.emoji_events,
                  iconColor: primaryGreen,
                  value: '$_skillsMastered',
                  label: 'Skills Mastered',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.book,
                  iconColor: const Color(0xFF3B82F6),
                  value: '$_activeCourses',
                  label: 'Active Courses',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.calendar_today,
                  iconColor: const Color(0xFFFF6B35),
                  value: '$_weeksStreak',
                  label: 'Weeks',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required Color primaryGreen,
    required Color darkGray,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: darkGray,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsCard(Color primaryGreen, Color darkGray, Color lightGray) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to achievements
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.workspace_premium,
                  color: primaryGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Achievements',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Badges & Certificates',
                      style: TextStyle(
                        fontSize: 12,
                        color: lightGray,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_newAchievements NEW',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: lightGray,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLearningHistoryCard(Color primaryGreen, Color darkGray, Color lightGray) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to learning history
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.history,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Past courses & lessons',
                      style: TextStyle(
                        fontSize: 12,
                        color: lightGray,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: lightGray,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(Color primaryGreen, Color lightGray) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0, primaryGreen, lightGray, false),
              _buildNavItem(Icons.book, 'Courses', 1, primaryGreen, lightGray, false),
              _buildNavItem(Icons.person, 'Profile', 2, primaryGreen, lightGray, true),
              _buildNavItem(Icons.leaderboard, 'Rank', 3, primaryGreen, lightGray, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    Color primaryGreen,
    Color lightGray,
    bool isActive,
  ) {
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else if (index == 1) {
          // TODO: Navigate to courses
        } else if (index == 2) {
          // Already on profile
        } else if (index == 3) {
          // TODO: Navigate to rank
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive ? primaryGreen.withOpacity(0.1) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? primaryGreen : lightGray,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              color: isActive ? primaryGreen : lightGray,
            ),
          ),
        ],
      ),
    );
  }
}
