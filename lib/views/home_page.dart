import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:internship_finder/models/job_model.dart';
import 'package:internship_finder/providers/auth_provider.dart';
import 'package:internship_finder/services/user_service.dart';
import 'package:internship_finder/views/job_details_page.dart';
import 'package:internship_finder/widgets/job_card.dart';
import 'package:internship_finder/widgets/section_header.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _userService = UserService();

  String _userNameToIcon(String? name) {
    if (name == null || name.trim().isEmpty) return '?';

    final trimmed = name.trim();

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.isEmpty) return '?';

    final firstWord = words[0];
    final lastWord = words[words.length - 1];

    final firstChar = firstWord.characters.first.toUpperCase();
    final lastChar = lastWord.characters.first.toUpperCase();

    return '$firstChar$lastChar';
  }

  Color _getAvatarColor(String name) {
    if (name.isEmpty) return Colors.grey;

    final int hash = name.hashCode.abs();

    final double hue = (hash % 360).toDouble();

    final HSLColor hslColor = HSLColor.fromAHSL(1.0, hue, 0.6, 0.45);

    return hslColor.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthController>().currentUser?.uid;

    List<JobModel> jobs = [
      JobModel(
        id: 1,
        logoAsset:
            "https://tse2.mm.bing.net/th/id/OIP.KQeUzJ4a2lwF-sxRdmWNfQHaHa?r=0&pid=Api&h=220&P=0",
        title: "Mobile App Developer Intern",
        company: 'Google',
        location: 'Remote',
        duration: '3-6 months',
        createdAt: '3 days ago',
        type: 'internship',
        description:
            'Join our mobile team to build and improve Android and iOS application. You will work with experienced engineers and learn how to develop real-world apps.',
        responsibilities: [
          'Develop and maintain Flutter mobile applications',
          'Collaborate with cross-functional teams',
          'Participate in code reviews',
          'Learn and apply best practices',
        ],
        requirements: [
          'Currently enrolled in a university program',
          'Basic knowledge of flutter or Android/IOS',
          'Good problem-solving skills',
          'Passionate about mobile development',
        ],
        benefits: [''],
        reviews: [''],
      ),
      JobModel(
        id: 2,
        logoAsset:
            "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Flutter_logo.svg/250px-Flutter_logo.svg.png?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=thumbnail&_=20230821075714",
        title: "Flutter Developer Intern",
        company: 'Tech Solutions',
        location: 'Yangon, Myanmar',
        createdAt: '5 days ago',
        duration: '3 months',
        type: 'Internship',
        description:
            'Join our mobile team to build and improve Android and iOS application. You will work with experienced engineers and learn how to develop real-world apps.',
        responsibilities: [
          'Develop and maintain Flutter mobile applications',
          'Collaborate with cross-functional teams',
          'Participate in code reviews',
          'Learn and apply best practices',
        ],
        requirements: [
          'Currently enrolled in a university program',
          'Basic knowledge of flutter or Android/IOS',
          'Good problem-solving skills',
          'Passionate about mobile development',
        ],
        benefits: [''],
        reviews: [''],
      ),
      JobModel(
        id: 3,
        logoAsset:
            "https://up.yimg.com/ib/th/id/OIP.EELRTA8uIS_1wVnRelrBGAHaHa?pid=Api&h=224&c=1&rs=1&qlt=95",
        title: "UI/UX Design Intern",
        company: 'Creative Studio',
        location: 'Remote',
        duration: '3 months',
        createdAt: '1 week ago',
        type: 'Internship',
        description:
            'Join our mobile team to build and improve Android and iOS application. You will work with experienced engineers and learn how to develop real-world apps.',
        responsibilities: [
          'Develop and maintain Flutter mobile applications',
          'Collaborate with cross-functional teams',
          'Participate in code reviews',
          'Learn and apply best practices',
        ],
        requirements: [
          'Currently enrolled in a university program',
          'Basic knowledge of flutter or Android/IOS',
          'Good problem-solving skills',
          'Passionate about mobile development',
        ],
        benefits: [''],
        reviews: [''],
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (uid != null)
                    StreamBuilder<Map<String, dynamic>?>(
                      stream: _userService.watchUserProfile(uid),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Unable to load user details.');
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const LinearProgressIndicator();
                        }

                        final profile = snapshot.data;

                        if (profile == null) {
                          return const Text('User profile not found.');
                        }

                        return _buildHeaderSection(context, uid);
                      },
                    ),

                  const SizedBox(height: 10),
                  _buildBannerSection(),
                  const SizedBox(height: 20),
                  _buildCategorySection(),
                  const SizedBox(height: 10),
                  SectionHeader(title: "Recommended for you ", onSeeAll: () {}),
                  const SizedBox(height: 10),
                  ...jobs.map(
                    (job) => JobCard(
                      title: job.title,
                      company: job.company,
                      location: job.location,
                      time: job.createdAt,
                      logoAsset: job.logoAsset,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => JobDetailsPage()),
                        );
                      },
                    ),
                  ),
                  SectionHeader(title: "Popular Skills", onSeeAll: () {}),
                  const SizedBox(height: 10),
                  _buildSkillSection(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, String? uid) {
    if (uid == null) {
      return const Text('Please log in to continue.');
    }

    return StreamBuilder<Map<String, dynamic>?>(
      stream: _userService.watchUserProfile(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Unable to load your profile.');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = snapshot.data;

        if (profile == null) {
          return const Text('Profile not found. Please complete your profile.');
        }

        final name = profile['name'] as String? ?? 'User';
        final photoUrl = profile['photoUrl'] as String?;

        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hello,',
                    style: TextStyle(color: Color(0xFF7B8495), fontSize: 17),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('👋', style: TextStyle(fontSize: 24)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    "Let's Build Future Together!",
                    style: TextStyle(color: Color(0xFF7B8495), fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: photoUrl != null
                      ? CachedNetworkImageProvider(photoUrl)
                      : null,
                  backgroundColor: _getAvatarColor(name),
                  child: photoUrl == null
                      ? Text(
                          _userNameToIcon(name),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildBannerSection() {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image(
                image: AssetImage("assets/images/register_banner.png"),
                fit: BoxFit.cover,
              ),
            ),

            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.shade900.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find Your\nDream Internship',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Gain real experience\nand grow your skills',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      disabledForegroundColor: Color(0xFF3B56F5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Explore Now',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildCategoryItems(
            icon: Icons.work,
            label: "Internships",
            backgroundColor: Color(0xFFE1EEFF),
            iconColor: Color(0xFF2878E8),
          ),
          const SizedBox(width: 30),
          _buildCategoryItems(
            icon: Icons.business,
            label: "Companies",
            backgroundColor: Color(0xFFEFE5FF),
            iconColor: Color(0xFF8052D6),
          ),
          const SizedBox(width: 30),
          _buildCategoryItems(
            icon: Icons.menu_book,
            label: "Learning",
            backgroundColor: Color(0xFFDDF8E9),
            iconColor: Color(0xFFD72D62),
          ),
          const SizedBox(width: 30),
          _buildCategoryItems(
            icon: Icons.bar_chart,
            label: "Progress",
            backgroundColor: Color(0xFFDDF8E9),
            iconColor: Color(0xFF16A36A),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillSection() {
    final skills = [
      {
        'name': 'Flutter',
        'color': const Color(0xFFE1F5FE),
        'textColor': const Color(0xFF0288D1),
      },
      {
        'name': 'Dart',
        'color': const Color(0xFFE8EAF6),
        'textColor': const Color(0xFF3F51B5),
      },
      {
        'name': 'UI/UX',
        'color': const Color(0xFFE8F5F9),
        'textColor': const Color(0xFF388E3C),
      },
      {
        'name': 'Git',
        'color': const Color(0xFFFFEBEE),
        'textColor': const Color(0xFFD32F2F),
      },
      {
        'name': 'Python',
        'color': const Color(0xFFF3E5F5),
        'textColor': const Color(0xFF7B1FA2),
      },
      {
        'name': 'Firebase',
        'color': const Color(0xFFFFF3E0),
        'textColor': const Color(0xFFE65100),
      },
      {
        'name': 'REST API',
        'color': const Color(0xFFE0F7FA),
        'textColor': const Color(0xFF0097A7),
      },
      {
        'name': 'Figma',
        'color': const Color(0xFFFCE4EC),
        'textColor': const Color(0xFFC2185B),
      },
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return _buildSkillChip(
          name: skill['name'] as String,
          color: skill['color'] as Color,
          textColor: skill['textColor'] as Color,
        );
      }).toList(),
    );
  }

  Widget _buildCategoryItems({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    return SizedBox(
      height: 100,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip({
    required name,
    required Color color,
    required textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
