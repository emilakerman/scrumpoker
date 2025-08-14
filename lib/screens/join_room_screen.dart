import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../services/session_service.dart';
import 'room_screen.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _roomCodeController;
  late TextEditingController _playerNameController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _roomCodeController = TextEditingController();
    _playerNameController = TextEditingController();
  }

  @override
  void dispose() {
    _roomCodeController.dispose();
    _playerNameController.dispose();
    super.dispose();
  }

  Future<void> _joinRoom() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await FirebaseService.joinRoom(
        _roomCodeController.text.trim(),
        _playerNameController.text.trim(),
      );

      // Save session data for persistence
      await SessionService.saveSession(
        room: result['room'],
        playerId: result['playerId'],
        playerName: _playerNameController.text.trim(),
        isCreator: false,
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
            content: Text('Failed to join room: $e'),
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
      appBar: AppBar(title: const Text('Join Room'), centerTitle: true),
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
                                      Icons.group_add,
                                      size: isDesktop ? 64 : 48,
                                      color: AppColors.hackberryPurple,
                                    ),

                                    SizedBox(height: isDesktop ? 16 : 12),

                                    Text(
                                      'Join Room',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),

                                    SizedBox(height: isDesktop ? 8 : 6),

                                    Text(
                                      'Enter the room code to join',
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

                              // Room Code
                              Text(
                                'Room Code',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                controller: _roomCodeController,
                                decoration: const InputDecoration(
                                  hintText: 'e.g., ABC123',
                                  prefixIcon: Icon(Icons.vpn_key),
                                ),
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(6),
                                  UpperCaseTextFormatter(),
                                ],
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter a room code';
                                  }
                                  if (value.trim().length != 6) {
                                    return 'Room code must be 6 characters';
                                  }
                                  return null;
                                },
                                textInputAction: TextInputAction.next,
                                textCapitalization:
                                    TextCapitalization.characters,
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
                                onFieldSubmitted: (_) => _joinRoom(),
                              ),

                              SizedBox(height: isDesktop ? 40 : 32),

                              // Join Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _joinRoom,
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
                                                Text('Joining Room...'),
                                              ],
                                            )
                                            : Text(
                                              'Join Room',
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
                                  color: AppColors.hackberryPurple.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 20,
                                      color: AppColors.hackberryPurple,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Ask the room creator for the 6-character room code',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          color: AppColors.hackberryPurple,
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

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
