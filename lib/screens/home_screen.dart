import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'create_room_screen.dart';
import 'join_room_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 800;
            final isTablet =
                constraints.maxWidth > 600 && constraints.maxWidth <= 800;

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 48.0 : 24.0),
                child: Column(
                  children: [
                    SizedBox(height: isDesktop ? 60 : 40),

                    // Logo and title section
                    _buildHeader(context, isDesktop),

                    SizedBox(height: isDesktop ? 80 : 60),

                    // Action cards
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isDesktop ? 800 : double.infinity,
                        ),
                        child:
                            isDesktop
                                ? _buildDesktopLayout(context)
                                : _buildMobileLayout(context, isTablet),
                      ),
                    ),

                    SizedBox(height: isDesktop ? 60 : 40),

                    // Footer
                    _buildFooter(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Column(
      children: [
        // Logo placeholder (you can replace with actual logo)
        Container(
          width: isDesktop ? 120 : 80,
          height: isDesktop ? 120 : 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.hackberryPurple, AppColors.hackberryOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isDesktop ? 24 : 16),
          ),
          child: Icon(
            Icons.psychology,
            color: Colors.white,
            size: isDesktop ? 60 : 40,
          ),
        ),

        SizedBox(height: isDesktop ? 24 : 16),

        Text(
          'Scrum Poker',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontSize: isDesktop ? 48 : 32,
            fontWeight: FontWeight.bold,
            color: AppColors.hackberryPurple,
          ),
        ),

        SizedBox(height: isDesktop ? 16 : 12),

        Text(
          'Plan and estimate your user stories together',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: isDesktop ? 20 : 16,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildCreateRoomCard(context, true)),
        const SizedBox(width: 32),
        Expanded(child: _buildJoinRoomCard(context, true)),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isTablet) {
    return Column(
      children: [
        _buildCreateRoomCard(context, false),
        SizedBox(height: isTablet ? 24 : 16),
        _buildJoinRoomCard(context, false),
      ],
    );
  }

  Widget _buildCreateRoomCard(BuildContext context, bool isDesktop) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 32.0 : 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: isDesktop ? 64 : 48,
              color: AppColors.hackberryOrange,
            ),

            SizedBox(height: isDesktop ? 24 : 16),

            Text(
              'Create Room',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            SizedBox(height: isDesktop ? 16 : 12),

            Text(
              'Start a new estimation session and invite your team members',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: isDesktop ? 32 : 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CreateRoomScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: isDesktop ? 16.0 : 12.0,
                  ),
                  child: Text(
                    'Create Room',
                    style: TextStyle(fontSize: isDesktop ? 18 : 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJoinRoomCard(BuildContext context, bool isDesktop) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 32.0 : 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.group_add,
              size: isDesktop ? 64 : 48,
              color: AppColors.hackberryPurple,
            ),

            SizedBox(height: isDesktop ? 24 : 16),

            Text(
              'Join Room',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            SizedBox(height: isDesktop ? 16 : 12),

            Text(
              'Enter a room code to join an existing estimation session',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: isDesktop ? 32 : 24),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const JoinRoomScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: isDesktop ? 16.0 : 12.0,
                  ),
                  child: Text(
                    'Join Room',
                    style: TextStyle(fontSize: isDesktop ? 18 : 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Text(
      'Powered by Hackberry',
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
    );
  }
}
