import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../services/session_service.dart';
import '../models/room.dart';
import '../models/player.dart';
import '../models/vote.dart';
import 'home_screen.dart';

class RoomScreen extends StatefulWidget {
  const RoomScreen({
    super.key,
    required this.room,
    required this.playerId,
    required this.playerName,
  });

  final Room room;
  final String playerId;
  final String playerName;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  late TextEditingController _storyController;
  Room? _currentRoom;
  List<Player> _players = [];
  List<Vote> _votes = [];
  String? _myVote;
  bool _isCreator = false;

  final List<String> _cardValues = [
    '?',
    '0',
    '0.5',
    '1',
    '2',
    '3',
    '5',
    '8',
    '13',
    '20',
    '40',
    '100',
  ];

  @override
  void initState() {
    super.initState();
    _storyController = TextEditingController();
    _currentRoom = widget.room;
    _isCreator = widget.playerId == widget.room.creatorId;
    _listenToRoomUpdates();
    _listenToPlayers();
    _listenToVotes();
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  void _listenToRoomUpdates() {
    FirebaseService.roomStream(widget.room.id).listen((room) {
      if (mounted && room != null) {
        setState(() {
          _currentRoom = room;
        });
      }
    });
  }

  void _listenToPlayers() {
    FirebaseService.playersStream(widget.room.id).listen((players) {
      if (mounted) {
        setState(() {
          _players = players;
        });
      }
    });
  }

  void _listenToVotes() {
    FirebaseService.votesStream(widget.room.id).listen((votes) {
      if (mounted) {
        setState(() {
          _votes = votes;
          _myVote =
              votes
                  .where((vote) => vote.playerId == widget.playerId)
                  .map((vote) => vote.value)
                  .firstOrNull;
        });
      }
    });
  }

  Future<void> _startVoting() async {
    if (_storyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a user story to estimate'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      await FirebaseService.startVoting(
        widget.room.id,
        _storyController.text.trim(),
      );
      _storyController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start voting: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _submitVote(String value) async {
    try {
      // If the player clicks on the same card they already voted for, deselect it
      if (_myVote == value) {
        await FirebaseService.removeVote(widget.room.id, widget.playerId);
      } else {
        await FirebaseService.submitVote(
          widget.room.id,
          widget.playerId,
          widget.playerName,
          value,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit vote: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _revealVotes() async {
    try {
      await FirebaseService.revealVotes(widget.room.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reveal votes: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _endVoting() async {
    try {
      await FirebaseService.endVoting(widget.room.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to end voting: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _copyRoomCode() {
    Clipboard.setData(ClipboardData(text: _currentRoom?.code ?? ''));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Room code copied to clipboard'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _leaveRoom() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Leave Room'),
            content: const Text('Are you sure you want to leave this room?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text('Leave'),
              ),
            ],
          ),
    );

    if (shouldLeave == true) {
      try {
        // Remove player from Firebase
        await FirebaseService.leaveRoom(widget.playerId);

        // Clear session data
        await SessionService.clearSession();

        if (mounted) {
          // Navigate back to home screen
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to leave room: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentRoom?.name ?? 'Room'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _copyRoomCode,
            tooltip: 'Copy room code',
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _leaveRoom,
            tooltip: 'Leave room',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 1200;
            final isTablet =
                constraints.maxWidth > 800 && constraints.maxWidth <= 1200;

            if (isDesktop) {
              return _buildDesktopLayout();
            } else if (isTablet) {
              return _buildTabletLayout();
            } else {
              return _buildMobileLayout();
            }
          },
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left panel - Room info and controls
          Expanded(
            flex: 1,
            child: Column(
              spacing: 16,
              children: [
                _buildRoomInfo(),
                if (_isCreator) _buildCreatorControls(),
                _buildPlayersList(),
              ],
            ),
          ),

          const SizedBox(width: 24),

          // Right panel - Voting area
          Expanded(flex: 2, child: _buildVotingArea()),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        spacing: 16,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(child: _buildRoomInfo()),
              Expanded(child: _buildPlayersList()),
            ],
          ),
          if (_isCreator) _buildCreatorControls(),
          _buildVotingArea(),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        spacing: 16,
        children: [
          _buildRoomInfo(),
          if (_isCreator) _buildCreatorControls(),
          _buildVotingArea(),
          _buildPlayersList(),
        ],
      ),
    );
  }

  Widget _buildRoomInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.meeting_room, color: AppColors.hackberryPurple),
                const SizedBox(width: 8),
                Text(
                  'Room Info',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _buildInfoRow('Room Code', _currentRoom?.code ?? ''),
            _buildInfoRow('Room Name', _currentRoom?.name ?? ''),
            _buildInfoRow('Players', '${_players.length}'),

            if (_currentRoom?.currentStory != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.hackberryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Story:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.hackberryOrange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentRoom!.currentStory!,
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              if (label == "Room Code")
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: _copyRoomCode,
                  tooltip: 'Copy room code',
                ),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorControls() {
    final canStartVoting = !(_currentRoom?.votingActive ?? false);
    final canReveal =
        (_currentRoom?.votingActive ?? false) &&
        !(_currentRoom?.showVotes ?? false);
    final canEnd = _currentRoom?.votingActive ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  color: AppColors.hackberryOrange,
                ),
                Text(
                  'Controls',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (canStartVoting) ...[
              TextField(
                controller: _storyController,
                decoration: const InputDecoration(
                  labelText: 'User Story',
                  hintText: 'Enter the user story to estimate...',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startVoting,
                  child: const Text('Start Voting'),
                ),
              ),
            ],

            if (canReveal) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _revealVotes,
                  child: const Text('Reveal Votes'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (canEnd) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _endVoting,
                  child: const Text('End Voting'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVotingArea() {
    final isVotingActive = _currentRoom?.votingActive ?? false;
    final showVotes = _currentRoom?.showVotes ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(Icons.how_to_vote, color: AppColors.hackberryPurple),
                Text(
                  'Voting',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (!isVotingActive) ...[
              Center(
                child: Column(
                  spacing: 16,
                  children: [
                    Icon(
                      Icons.pending_actions,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    Text(
                      'Waiting for voting to start...',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              if (showVotes) ...[
                _buildVoteResults(),
              ] else ...[
                _buildVotingCards(),
                const SizedBox(height: 16),
                _buildVotingStatus(),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVotingCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 32) / 4; // 4 cards per row

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              _cardValues.map((value) {
                final isSelected = _myVote == value;
                return SizedBox(
                  width: cardWidth.clamp(60.0, 120.0),
                  height: cardWidth.clamp(80.0, 140.0) * 1.4,
                  child: GestureDetector(
                    onTap: () => _submitVote(value),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? AppColors.hackberryOrange
                                : Colors.white,
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.hackberryOrange
                                  : AppColors.hackberryPurple,
                          width: isSelected ? 3 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color:
                                isSelected
                                    ? Colors.white
                                    : AppColors.hackberryPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildVotingStatus() {
    // Create a map of player IDs to ensure we're counting unique voters
    final votedPlayerIds =
        _votes
            .where((vote) => vote.value != null)
            .map((vote) => vote.playerId)
            .toSet(); // Use Set to ensure uniqueness

    final votedPlayers = votedPlayerIds.length;
    final totalPlayers = _players.length;

    return Column(
      spacing: 8,
      children: [
        LinearProgressIndicator(
          value: totalPlayers > 0 ? votedPlayers / totalPlayers : 0,
          backgroundColor: AppColors.hackberryPurple.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.hackberryOrange),
        ),
        Text(
          '$votedPlayers of $totalPlayers players voted',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildVoteResults() {
    final voteMap = <String, int>{};
    final votesByValue = <String, List<Vote>>{};

    for (final vote in _votes) {
      if (vote.value != null) {
        voteMap[vote.value!] = (voteMap[vote.value!] ?? 0) + 1;
        votesByValue[vote.value!] =
            (votesByValue[vote.value!] ?? [])..add(vote);
      }
    }

    final sortedVotes =
        voteMap.entries.toList()..sort((a, b) {
          // Try to sort numerically first, fallback to string comparison
          final aNum = double.tryParse(a.key);
          final bNum = double.tryParse(b.key);
          if (aNum != null && bNum != null) {
            return aNum.compareTo(bNum);
          }
          return a.key.compareTo(b.key);
        });

    return Column(
      children: [
        Text(
          'Results',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.hackberryPurple,
          ),
        ),
        const SizedBox(height: 16),

        // Vote distribution bars
        ...sortedVotes.map(
          (entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vote value and count bar
                Row(
                  spacing: 12,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.hackberryOrange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.hackberryPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: entry.value / _votes.length,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.hackberryPurple,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '${entry.value}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),

                // Show who voted for this value
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 52.0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children:
                        votesByValue[entry.key]?.map((vote) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.hackberryPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.hackberryPurple.withOpacity(
                                  0.3,
                                ),
                              ),
                            ),
                            child: Text(
                              vote.playerName,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.hackberryPurple,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList() ??
                        [],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Summary statistics
        if (sortedVotes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.hackberryOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  'Summary',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.hackberryOrange,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem('Total Votes', '${_votes.length}'),
                    _buildSummaryItem('Unique Values', '${sortedVotes.length}'),
                    if (_hasNumericVotes(sortedVotes))
                      _buildSummaryItem(
                        'Average',
                        _calculateAverage(sortedVotes),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.hackberryOrange,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  bool _hasNumericVotes(List<MapEntry<String, int>> votes) {
    return votes.any((entry) => double.tryParse(entry.key) != null);
  }

  String _calculateAverage(List<MapEntry<String, int>> votes) {
    double total = 0;
    int count = 0;

    for (final entry in votes) {
      final numValue = double.tryParse(entry.key);
      if (numValue != null) {
        total += numValue * entry.value;
        count += entry.value;
      }
    }

    if (count == 0) return '-';
    return (total / count).toStringAsFixed(1);
  }

  Widget _buildPlayersList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.group, color: AppColors.hackberryPurple),
                const SizedBox(width: 8),
                Text(
                  'Players (${_players.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ..._players.map((player) {
              final hasVoted = _votes.any(
                (vote) => vote.playerId == player.id && vote.value != null,
              );
              final playerVote =
                  _currentRoom?.showVotes == true
                      ? _votes
                          .where((vote) => vote.playerId == player.id)
                          .firstOrNull
                          ?.value
                      : null;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor:
                          player.isCreator
                              ? AppColors.hackberryOrange
                              : AppColors.hackberryPurple,
                      child: Text(
                        player.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        player.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (player.isCreator)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.hackberryOrange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'HOST',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.hackberryOrange,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    if (_currentRoom?.votingActive == true) ...[
                      if (_currentRoom?.showVotes == true && playerVote != null)
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.hackberryOrange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              playerVote,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                      else
                        Icon(
                          hasVoted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color:
                              hasVoted
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                          size: 20,
                        ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
