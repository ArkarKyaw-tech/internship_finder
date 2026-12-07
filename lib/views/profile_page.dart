import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internship_finder/providers/auth_provider.dart';
import 'package:internship_finder/services/google_auth_service.dart';
import 'package:internship_finder/services/google_drive_storage_service.dart';
import 'package:internship_finder/services/user_service.dart';
import 'package:mime/mime.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF1E293B)),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Header Card
            const _ProfileHeaderCard(),
            const SizedBox(height: 16),

            // Quick Stats Row (Matches "My Applications" pastel cards)
            const _QuickStatsRow(),
            const SizedBox(height: 16),

            // My Resume / CV Card
            const _ResumeCard(),
            const SizedBox(height: 20),

            // My Skills Section (Matches "Popular Skills" pastel chips)
            _SectionHeader(
              title: 'My Skills',
              actionText: 'Edit',
              onTap: () {},
            ),
            const SizedBox(height: 10),
            const _SkillsWrap(),
            const SizedBox(height: 20),

            // Account & Preferences Menu
            const _SectionHeader(title: 'Account & Preferences'),
            const SizedBox(height: 10),
            _MenuCard(
              items: [
                _MenuItemData(
                  icon: Icons.bookmark_border_rounded,
                  iconBg: const Color(0xFFE0ECFF),
                  iconColor: const Color(0xFF2E5BFF),
                  title: 'Saved Internships',
                  subtitle: '4 opportunities saved',
                  onTap: () {},
                ),
                _MenuItemData(
                  icon: Icons.tune_rounded,
                  iconBg: const Color(0xFFEDE9FE),
                  iconColor: const Color(0xFF7C3AED),
                  title: 'Career Preferences',
                  subtitle: 'Mobile Dev · Remote · 3–6 months',
                  onTap: () {},
                ),
                _MenuItemData(
                  icon: Icons.notifications_none_rounded,
                  iconBg: const Color(0xFFFCE7F3),
                  iconColor: const Color(0xFFDB2777),
                  title: 'Notifications',
                  subtitle: 'Job alerts & interview reminders',
                  onTap: () {},
                ),
                _MenuItemData(
                  icon: Icons.help_outline_rounded,
                  iconBg: const Color(0xFFDCFCE7),
                  iconColor: const Color(0xFF16A34A),
                  title: 'Help & Support',
                  subtitle: 'FAQs & career guidance',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Log Out Card
            Consumer<AuthController>(
              builder: (context, provider, child) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: provider.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : ListTile(
                          onTap: () async {
                            if (provider.isLoading) return;
                            provider.logout();
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.logout_rounded,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                          ),
                          title: const Text(
                            'Log Out',
                            style: TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatefulWidget {
  const _ProfileHeaderCard();

  @override
  State<_ProfileHeaderCard> createState() => _ProfileHeaderCardState();
}

class _ProfileHeaderCardState extends State<_ProfileHeaderCard> {
  final GoogleAuthService _googleAuthService = GoogleAuthService();
  final GoogleDriveStorageService _googleDriveStorageService =
      GoogleDriveStorageService();

  final UserService _userService = UserService();

  final ImagePicker _picker = ImagePicker();

  bool _isUploading = false;

  static const int maxFileSizeInBytes = 5 * 1024 * 1024;
  static const Set<String> allowedMimeTypes = {
    'image/jpg',
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  static const Map<String, String> mimeToLabel = {
    'image/jpg': 'JPG',
    'image/jpeg': 'JPEG',
    'image/png': 'PNG',
    'image/webp': 'WebP',
  };

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String? _validate(int sizeInBytes, String? mimeType) {
    if (mimeType == null || !allowedMimeTypes.contains(mimeType)) {
      return 'Not allowed image format.\nAllowed JPEG, PNG, Webp.';
    }
    if (sizeInBytes > maxFileSizeInBytes) {
      return 'Image must be smaller than 5 MB.';
    }
    return null;
  }

  Future<void> _pickAndCropImage(ImageSource source) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Please log in first.');
      return;
    }
    if (_isUploading) return;

    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return;

      final int pickedSize = await pickedFile.length();
      final String? pickedMime = lookupMimeType(pickedFile.path);
      final String? pickedError = _validate(pickedSize, pickedMime);
      if (pickedError != null) {
        _showMessage(pickedError);
        return;
      }

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Picture',
            toolbarColor: Colors.blue,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: true,
          ),
          IOSUiSettings(title: 'Crop Profile Picture'),
        ],
      );

      if (croppedFile == null) return;

      final File imageFile = File(croppedFile.path);
      final int fileSize = await imageFile.length();
      final String? mimeType = lookupMimeType(imageFile.path);
      final String? croppedError = _validate(fileSize, mimeType);

      if (croppedError != null) {
        _showMessage(croppedError);
        return;
      }

      setState(() {
        _isUploading = true;
      });

      final driveApi = await _googleAuthService.authorizeDriveAccess();

      final String fileId = await _googleDriveStorageService.uploadProfileImage(
        driveApi: driveApi,
        imageFile: imageFile,
        userId: user.uid,
      );

      final photoUrl =
          'https://www.googleapis.com/drive/v3/files/$fileId?alt=media';

      await _userService.updateProfileImage(uid: user.uid, photoUrl: photoUrl);

      if (!mounted) return;

      _showMessage(
        'Successfully select (${mimeToLabel[mimeType] ?? mimeType} image size and ${_formatBytes(fileSize)} type.)',
        isError: false,
      );
    } catch (error, stackTrace) {
      if (!mounted) return;
      debugPrint("Upload image error $error");

      _showMessage('Unable to update profile image. Please try again');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickAndCropImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickAndCropImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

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
    final uid = context.watch<AuthController>().currentUser!.uid;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          StreamBuilder(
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
                return const Text(
                  'Profile not found. Please complete your profile.',
                );
              }

              var name = profile['name'] as String? ?? 'User';
              final photoUrl = profile['photoUrl'] as String?;
              final token = _googleAuthService.driveAccessToken;

              return Row(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundImage: photoUrl != null
                            ? CachedNetworkImageProvider(
                                photoUrl,
                                headers: {'Authorization': 'Bearer $token'},
                              )
                            : null,
                        backgroundColor: _getAvatarColor(name),
                        child: photoUrl == null
                            ? Text(
                                _userNameToIcon(name),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      InkWell(
                        onTap: _isUploading
                            ? null
                            : _showImageSourceBottomSheet,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E5BFF),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Consumer<AuthController>(
                    builder: (context, provider, child) {
                      final displayName = provider.currentUser?.displayName;
                      if (displayName != null) {
                        name = displayName.toString();
                      }
                      return Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Flutter & Mobile App Developer',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF475569),
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Color(0xFF64748B),
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Yangon, Myanmar',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E5BFF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 5),
          if (_isUploading) ...[LinearProgressIndicator()],
          const SizedBox(height: 16),

          // Profile Completion Bar (matches "My Progress" green indicator)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profile Strength',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      '85%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.85,
                    minHeight: 7,
                    backgroundColor: Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _StatTile(
            count: '5',
            label: 'Applied',
            bgColor: Color(0xFFEBF3FF),
            textColor: Color(0xFF2E5BFF),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            count: '2',
            label: 'In Review',
            bgColor: Color(0xFFFFF4E5),
            textColor: Color(0xFFD97706),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            count: '1',
            label: 'Interview',
            bgColor: Color(0xFFF3EBFF),
            textColor: Color(0xFF7C3AED),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.count,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  final String count;
  final String label;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE0ECFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: Color(0xFF2E5BFF),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Resume / CV',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Name_Flutter_CV.pdf · Updated',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Update',
              style: TextStyle(
                color: Color(0xFF2E5BFF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.actionText, this.onTap});

  final String title;
  final String? actionText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionText!,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E5BFF),
              ),
            ),
          ),
      ],
    );
  }
}

class _SkillsWrap extends StatelessWidget {
  const _SkillsWrap();

  @override
  Widget build(BuildContext context) {
    const skills = [
      ('Flutter', Color(0xFFE0ECFF), Color(0xFF1D4ED8)),
      ('Dart', Color(0xFFE0F2FE), Color(0xFF0369A1)),
      ('UI/UX', Color(0xFFDCFCE7), Color(0xFF15803D)),
      ('Git', Color(0xFFFEE2E2), Color(0xFFB91C1C)),
      ('Firebase', Color(0xFFFEF3C7), Color(0xFFB45309)),
      ('REST API', Color(0xFFEDE9FE), Color(0xFF6D28D9)),
      ('Figma', Color(0xFFFCE7F3), Color(0xFFBE185D)),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final skill in skills)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: skill.$2,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                skill.$1,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: skill.$3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItemData> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            ListTile(
              onTap: items[i].onTap,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 3,
              ),
              leading: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: items[i].iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(items[i].icon, color: items[i].iconColor, size: 20),
              ),
              title: Text(
                items[i].title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              subtitle: Text(
                items[i].subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
              ),
            ),
            if (i < items.length - 1)
              const Divider(
                height: 1,
                indent: 60,
                endIndent: 14,
                color: Color(0xFFF1F5F9),
              ),
          ],
        ],
      ),
    );
  }
}

class _MenuItemData {
  const _MenuItemData({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}
