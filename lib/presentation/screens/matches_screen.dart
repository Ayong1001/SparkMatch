import 'package:dating_app/data/models/users/user_model.dart';
import 'package:dating_app/data/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  @override
  void initState() {
    super.initState();
    // In a real app, the user ID would come from AuthProvider
    // For prototype, we trigger fetch if current user is set, or we might need a way to set 'current user'
    // Let's assume for now we might trigger it manually or via a temporary login button if needed.
    // Ideally, Home/Splash screen initializes this. 
    // For now, let's just listen to the provider.
    
    // Trigger a refresh if we have a user
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.currentUser != null) {
      userProvider.fetchMatches(userProvider.currentUser!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final matches = userProvider.matches;

    if (userProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matches'),
        automaticallyImplyLeading: false,
        actions: [
           IconButton(
             icon: const Icon(Icons.refresh),
             onPressed: () {
                if (userProvider.currentUser != null) {
                  userProvider.fetchMatches(userProvider.currentUser!.id);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please log in/register first (Mock)')),
                  );
                }
             },
           )
        ],
      ),
      body: matches.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 60,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userProvider.currentUser == null 
                        ? 'Not logged in' 
                        : 'No matches yet',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keep swiping to find matches!',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65, // Taller for score info
              ),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final matchData = matches[index];
                final user = User.fromJson(matchData['user']);
                final score = matchData['score'];
                return _buildMatchCard(user, score);
              },
            ),
    );
  }

  Widget _buildMatchCard(User user, double score) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Image.network(
            user.photoUrl.isNotEmpty ? user.photoUrl : 'https://via.placeholder.com/150',
            errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300], child: const Icon(Icons.person, size: 50)),
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.pink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${(score * 10).toStringAsFixed(1)}%', // Just a display format
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user.name}, ${user.age}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Traits: N:${user.neuroticism.toStringAsFixed(1)} O:${user.openness.toStringAsFixed(1)}',
                   style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
                // const SizedBox(height: 4),
                // Row(
                //   children: [
                //     const Icon(Icons.location_on,
                //         size: 14, color: Colors.white70),
                //     const SizedBox(width: 4),
                //     Text(
                //       '${user.distance} miles',
                //       style: const TextStyle(
                //         color: Colors.white70,
                //         fontSize: 12,
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
