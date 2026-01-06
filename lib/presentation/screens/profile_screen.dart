import 'package:dating_app/core/constants/app_colors.dart';
import 'package:dating_app/data/models/users/user_model.dart';
import 'package:dating_app/data/providers/user_provider.dart';
import 'package:dating_app/presentation/screens/personality_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<UserProvider>().logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out')),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: user == null
            ? _buildLoginView(context)
            : _buildUserProfile(context, user),
      ),
    );
  }

  void _showLoginByIdDialog(BuildContext context) {
    final idController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login'),
        content: TextField(
          controller: idController,
          decoration: const InputDecoration(labelText: 'User ID'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final userId = idController.text.trim();
              if (userId.isNotEmpty) {
                context.read<UserProvider>().initializeUser(userId);
              }
              Navigator.pop(context);
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.person_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Welcome to SparkMatch',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Discover people based on personality and interests.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PersonalityTestScreen()),
              ).then((scores) {
                if (scores != null && scores is Map<String, double>) {
                  _showRegistrationDialog(context, scores);
                }
              });
            },
            child: const Text('Take Personality Test & Register'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              // Mock Login for ID 1
              context.read<UserProvider>().initializeUser('1');
            },
            child: const Text('Login as Test User (ID: 1)'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              _showLoginByIdDialog(context);
            },
            child: const Text('Login with User ID'),
          ),
          if (context.watch<UserProvider>().error != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                'Error: ${context.watch<UserProvider>().error}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  void _showRegistrationDialog(BuildContext context, Map<String, double> scores) {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final bioController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Registration'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: ageController,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(labelText: 'Bio'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newUser = User(
                id: '', // Backend assigns ID
                name: nameController.text.isEmpty ? 'New User' : nameController.text,
                age: int.tryParse(ageController.text) ?? 18,
                photoUrl: 'https://randomuser.me/api/portraits/lego/1.jpg',
                bio: bioController.text.isEmpty ? 'Hello world!' : bioController.text,
                distance: 0,
                interests: ['coding', 'music', 'travel'], // Mock interests
                openness: scores['Openness'] ?? 0,
                conscientiousness: scores['Conscientiousness'] ?? 0,
                extraversion: scores['Extraversion'] ?? 0,
                agreeableness: scores['Agreeableness'] ?? 0,
                neuroticism: scores['Neuroticism'] ?? 0,
              );

              context.read<UserProvider>().registerUser(newUser, 'password123');
              Navigator.pop(context);
            },
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context, User user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundImage: NetworkImage(
            user.photoUrl.isNotEmpty
                ? user.photoUrl
                : 'https://via.placeholder.com/150',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          '${user.age} years old',
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.pink.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About Me',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                user.bio.isNotEmpty ? user.bio : 'No bio provided.',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Personality Profile',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        _buildTraitRow('Openness', user.openness),
        _buildTraitRow('Conscientiousness', user.conscientiousness),
        _buildTraitRow('Extraversion', user.extraversion),
        _buildTraitRow('Agreeableness', user.agreeableness),
        _buildTraitRow('Neuroticism', user.neuroticism),
        const SizedBox(height: 30),
        _buildProfileButton(
          icon: Icons.edit,
          text: 'Edit Profile',
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildTraitRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value, // 0.0 to 1.0
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                color: _getColorForScore(value),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              (value * 100).toInt().toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getColorForScore(double value) {
    if (value < 0.3) return Colors.blue.shade300;
    if (value < 0.7) return Colors.purple.shade300;
    return Colors.pink.shade400;
  }

  Widget _buildProfileButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: onPressed,
      contentPadding: EdgeInsets.zero,
    );
  }
}
