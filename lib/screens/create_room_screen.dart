import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../services/session_service.dart';
import 'room_screen.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _roomNameController;
  late TextEditingController _playerNameController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _roomNameController = TextEditingController();
    _playerNameController = TextEditingController();
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    _playerNameController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await FirebaseService.createRoom(
        _roomNameController.text.trim(),
        _playerNameController.text.trim(),
      );

      // Save session data for persistence
      await SessionService.saveSession(
        room: result['room'],
        playerId: result['playerId'],
        playerName: _playerNameController.text.trim(),
        isCreator: true,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder:
                (context) => RoomScreen(
                  room: result['room'],
                  playerId: result['playerId'],
                  playerName: _playerNameController.text.trim(),
                ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create room: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Room'), centerTitle: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 800;

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 48.0 : 24.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 500 : double.infinity,
                    ),
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(isDesktop ? 40.0 : 24.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.add_circle_outline,
                                      size: isDesktop ? 64 : 48,
                                      color: AppColors.hackberryOrange,
                                    ),

                                    SizedBox(height: isDesktop ? 16 : 12),

                                    Text(
                                      'Create New Room',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),

                                    SizedBox(height: isDesktop ? 8 : 6),

                                    Text(
                                      'Set up your estimation session',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: isDesktop ? 40 : 32),

                              // Room Name
                              Text(
                                'Room Name',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                controller: _roomNameController,
                                decoration: const InputDecoration(
                                  hintText: 'e.g., Sprint Planning - Week 1',
                                  prefixIcon: Icon(Icons.meeting_room),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter a room name';
                                  }
                                  if (value.trim().length < 3) {
                                    return 'Room name must be at least 3 characters';
                                  }
                                  return null;
                                },
                                textInputAction: TextInputAction.next,
                              ),

                              SizedBox(height: isDesktop ? 24 : 20),

                              // Player Name
                              Text(
                                'Your Name',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                controller: _playerNameController,
                                decoration: const InputDecoration(
                                  hintText: 'e.g., John Doe',
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your name';
                                  }
                                  if (value.trim().length < 2) {
                                    return 'Name must be at least 2 characters';
                                  }
                                  return null;
                                },
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _createRoom(),
                              ),

                              SizedBox(height: isDesktop ? 40 : 32),

                              // Create Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _createRoom,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: isDesktop ? 16.0 : 12.0,
                                    ),
                                    child:
                                        _isLoading
                                            ? const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white),
                                                  ),
                                                ),
                                                SizedBox(width: 12),
                                                Text('Creating Room...'),
                                              ],
                                            )
                                            : Text(
                                              'Create Room',
                                              style: TextStyle(
                                                fontSize: isDesktop ? 18 : 16,
                                              ),
                                            ),
                                  ),
                                ),
                              ),

                              SizedBox(height: isDesktop ? 16 : 12),

                              // Info text
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.hackberryOrange.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 20,
                                      color: AppColors.hackberryOrange,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'You\'ll get a room code to share with your team',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          color: AppColors.hackberryOrange,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
