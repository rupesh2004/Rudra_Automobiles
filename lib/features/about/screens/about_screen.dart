import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final currentHour = now.hour;
    final currentMinute = now.minute;
    final currentDay = now.weekday;

    // Check if open now
    bool isOpen = true;

    if (currentDay == 7) {
      isOpen = false;
    } else {
      if (currentDay == 2 || currentDay == 4) {
        final openMinutes = 9 * 60;
        final closeMinutes = 18 * 60 + 26;
        final currentMinutes = currentHour * 60 + currentMinute;
        if (currentMinutes < openMinutes || currentMinutes > closeMinutes) {
          isOpen = false;
        }
      } else {
        final openMinutes = 9 * 60;
        final closeMinutes = 18 * 60;
        final currentMinutes = currentHour * 60 + currentMinute;
        if (currentMinutes < openMinutes || currentMinutes > closeMinutes) {
          isOpen = false;
        }
      }
    }

    final List<Map<String, dynamic>> hours = [
      {'day': 'Monday', 'hours': '9 am–6 pm', 'isOpen': true},
      {'day': 'Tuesday', 'hours': '9 am–6:26 pm', 'isOpen': true},
      {'day': 'Wednesday', 'hours': '9 am–6 pm', 'isOpen': true},
      {'day': 'Thursday', 'hours': '9 am–6:26 pm', 'isOpen': true},
      {'day': 'Friday', 'hours': '9 am–6 pm', 'isOpen': true},
      {'day': 'Saturday', 'hours': '9 am–6 pm', 'isOpen': true},
      {'day': 'Sunday', 'hours': 'Closed', 'isOpen': false},
    ];

    // Google Maps photo links – these are not direct images, but links to map views
    final List<String> photoLinks = [
      'https://maps.app.goo.gl/EptVvLmBdZm8w81L9',
      'https://maps.app.goo.gl/dADzcehwaW5WUsuh9',
      'https://maps.app.goo.gl/4jyocEwacBbHuhKa9',
      'https://maps.app.goo.gl/4osrdLEfj5pWv7j29',
      'https://maps.app.goo.gl/BScUZasWXXhtD7Pj9',
    ];

    final String viewMoreLink = 'https://maps.app.goo.gl/P1BLLfk41K94G5AC6';

    // Instagram handles
    final String garageUsername = 'rudra_autogarage_'; // corrected
    final String ownerUsername = 'turbocharge_7684susha';

    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Garage Header ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RUDRA',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'AUTOMOBILES',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CARE FOR YOUR DRIVE',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Open/Closed status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isOpen ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isOpen ? 'Open Now' : 'Closed',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Location & Contact ---
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location & Contact',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      value: 'Nearshiva Ganga cement pipe factory, Haroli, Maharashtra 416419',
                    ),
                    _buildDivider(context),
                    _buildInfoRow(
                      context,
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: '088880 69460',
                      isClickable: true,
                      onTap: () => _launchPhone('08888069460'),
                    ),
                    _buildDivider(context),
                    _buildInfoRow(
                      context,
                      icon: Icons.map_outlined,
                      label: 'Location',
                      value: 'View on Google Maps',
                      isClickable: true,
                      onTap: () => _launchMap('https://maps.app.goo.gl/BNtc3GEgyBacTMn76'),
                    ),
                    _buildDivider(context),
                    _buildInfoRow(
                      context,
                      icon: Icons.camera_alt_outlined,
                      label: 'Instagram',
                      value: '@$garageUsername',
                      isClickable: true,
                      onTap: () => _launchInstagram(context, garageUsername),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Business Hours ---
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Hours',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...hours.map((day) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  day['day'],
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: day['day'] == 'Sunday'
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: day['isOpen']
                                      ? Colors.green.withOpacity(0.12)
                                      : Colors.red.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  day['hours'],
                                  style: TextStyle(
                                    color: day['isOpen']
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tuesday & Thursday open till 6:26 PM',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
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
            const SizedBox(height: 16),

            // --- Owner Details (without user icon overlay) ---
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                          backgroundImage: const AssetImage('assets/images/owner_logo.png'),
                          onBackgroundImageError: (exception, stackTrace) {
                            // Fallback: show a garage icon or initials
                          },
                          // ❌ Removed child: Icon(...)
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sushant Balaso Patil',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Garage Owner & Manager',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Owner Instagram
                              InkWell(
                                onTap: () => _launchInstagram(context, ownerUsername),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.camera_alt_outlined,
                                      size: 14,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '@$ownerUsername',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              // Owner Phone (tap to call)
                              InkWell(
                                onTap: () => _launchPhone('8888069460'),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.phone_outlined,
                                      size: 14,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '8888069460',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isClickable = false,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: isClickable ? onTap : null,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: isClickable
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                      fontWeight: isClickable ? FontWeight.w500 : FontWeight.normal,
                      decoration: isClickable ? TextDecoration.underline : null,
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

  Widget _buildDivider(BuildContext context) {
    final theme = Theme.of(context);
    return Divider(
      color: theme.colorScheme.outline.withOpacity(0.2),
      height: 1,
      thickness: 1,
    );
  }

  // ----- Instagram Launcher (simplified: opens web URL) -----
  void _launchInstagram(BuildContext context, String username) async {
    final url = 'https://www.instagram.com/$username/';
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Instagram. Please check your internet connection.'),
        ),
      );
    }
  }

  // ----- Launch Functions -----
  void _launchPhone(String phone) async {
    final url = 'tel:$phone';
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      // ignore
    }
  }

  void _launchMap(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      // ignore
    }
  }

  void _launchURL(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      // ignore
    }
  }
}