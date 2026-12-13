import 'package:flutter/material.dart';

import '../models/damage_report.dart';
import '../services/camera_service.dart';
import '../services/detection_service.dart';
import '../services/location_service.dart';
import '../services/report_service.dart';
import '../widgets/report_detail_sheet.dart';
import 'login_screen.dart';
import 'map_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDashboardScreen({
    super.key,
    required this.user,
  });

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _selectedIndex = 0;

  static const Color primaryBlue = Color(0xFF0755D9);
  static const Color darkBlue = Color(0xFF082D64);
  static const Color bgColor = Color(0xFFF6F9FF);

  String get _fullName =>
      (widget.user['fullName'] ?? 'RoadFix User').toString();
  String get _email => (widget.user['email'] ?? '').toString();
  String get _phoneNumber => (widget.user['phoneNumber'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    ReportService.load();
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showPlaceholder(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature screen will be connected next.')),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ---------------------------------------------------------------------
  // SCAN ROAD FLOW: photo -> location -> detection -> confirm -> save
  // ---------------------------------------------------------------------

  void _showLoading(String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 18),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }

  void _hideLoading() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<String?> _chooseSource() {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: primaryBlue),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: primaryBlue),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _scanRoad() async {
    final source = await _chooseSource();
    if (source == null || !mounted) return;

    String? imagePath;
    try {
      imagePath = source == 'camera'
          ? await CameraService.takePhoto()
          : await CameraService.pickFromGallery();
    } catch (_) {
      if (mounted) _showMessage('Could not open the camera or gallery.');
      return;
    }
    if (imagePath == null || !mounted) return;

    _showLoading('Analysing road photo...');
    LocationResult location;
    DetectionResult detection;
    try {
      location = await LocationService.getCurrent();
      detection = await DetectionService.analyze(imagePath);
    } catch (_) {
      if (mounted) {
        _hideLoading();
        _showMessage('Something went wrong. Please try again.');
      }
      return;
    }
    if (!mounted) return;
    _hideLoading();

    if (!location.ok) {
      _showMessage(location.error ?? 'Could not get your location.');
      return;
    }

    final confirmed = await _confirmReport(
      imagePath: imagePath,
      detection: detection,
      latitude: location.latitude!,
      longitude: location.longitude!,
    );
    if (confirmed != true || !mounted) return;

    await ReportService.add(
      DamageReport(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: imagePath,
        latitude: location.latitude!,
        longitude: location.longitude!,
        damageType: detection.damageType,
        confidence: detection.confidence,
        severity: detection.severity,
        createdAt: DateTime.now(),
      ),
    );

    if (!mounted) return;
    _showMessage('Report saved.');
    setState(() => _selectedIndex = 1);
  }

  Future<bool?> _confirmReport({
    required String imagePath,
    required DetectionResult detection,
    required double latitude,
    required double longitude,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Detection result',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: reportImage(imagePath, height: 190),
              ),
              const SizedBox(height: 12),
              if (detection.isDemo)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Demo result: the YOLO model is not connected yet, '
                    'so this damage type is only test data.',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
              detailRow('Damage', detection.damageType),
              detailRow('Severity', detection.severity),
              detailRow(
                'Confidence',
                '${(detection.confidence * 100).toStringAsFixed(0)}%',
              ),
              detailRow(
                'Location',
                '${latitude.toStringAsFixed(5)}, '
                    '${longitude.toStringAsFixed(5)}',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text('Discard'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text('Save report'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkBlue),
        title: const Text(
          'RoadFix',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: primaryBlue,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showPlaceholder('Notifications'),
            icon: const Icon(Icons.notifications_rounded, color: primaryBlue),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          _buildMyReportsTab(),
          _buildMapTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryBlue,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'My Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // HOME TAB
  // ---------------------------------------------------------------------

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome, $_fullName',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A47B8), Color(0xFF1F75FE)],
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detect. Report. Improve.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Help build safer roads\nfor everyone in Nepal.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _scanRoad,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text(
                      'Scan Road',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _dashboardTile(
                icon: Icons.description_rounded,
                label: 'View\nReports',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              _dashboardTile(
                icon: Icons.location_on_rounded,
                label: 'Track\nStatus',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              _dashboardTile(
                icon: Icons.info_rounded,
                label: 'About Us',
                onTap: () => _showPlaceholder('About Us'),
              ),
              _dashboardTile(
                icon: Icons.settings_rounded,
                label: 'Settings',
                onTap: () => _showPlaceholder('Settings'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Quick Links',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => setState(() => _selectedIndex = 2),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDCE5F2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.map_rounded, color: primaryBlue),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Road Map',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: darkBlue,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded,
                      color: primaryBlue, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashboardTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFDCE5F2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: primaryBlue, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: darkBlue,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // MY REPORTS TAB
  // ---------------------------------------------------------------------

  Widget _buildMyReportsTab() {
    return ValueListenableBuilder<List<DamageReport>>(
      valueListenable: ReportService.reports,
      builder: (context, reports, _) {
        if (reports.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No road damage reports submitted yet.\n'
                'Tap "Scan Road" on Home to report one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          itemCount: reports.length,
          itemBuilder: (context, index) => _reportCard(reports[index]),
        );
      },
    );
  }

  Widget _reportCard(DamageReport report) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFDCE5F2)),
        ),
        child: InkWell(
          onTap: () => showReportDetails(context, report),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: reportImage(report.imagePath, width: 72, height: 72),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.damageType,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: darkBlue,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatDate(report.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          severityChip(report.severity),
                          const SizedBox(width: 8),
                          Text(
                            report.status,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(report),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(DamageReport report) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete report?'),
        content: const Text('This report and its photo will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ReportService.delete(report.id);
    }
  }

  // ---------------------------------------------------------------------
  // MAP TAB
  // ---------------------------------------------------------------------

  Widget _buildMapTab() {
    return const MapScreen();
  }

  // ---------------------------------------------------------------------
  // PROFILE TAB
  // ---------------------------------------------------------------------

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFDCE8FF),
            child: Icon(Icons.person_rounded, size: 48, color: primaryBlue),
          ),
          const SizedBox(height: 12),
          Text(
            _fullName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _email,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          if (_phoneNumber.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              _phoneNumber,
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
          const SizedBox(height: 22),
          _profileItem(
            icon: Icons.description_outlined,
            title: 'My Reports',
            onTap: () => setState(() => _selectedIndex = 1),
          ),
          _profileItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () => _showPlaceholder('Notifications'),
          ),
          _profileItem(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            onTap: () => _showPlaceholder('Help & Support'),
          ),
          _profileItem(
            icon: Icons.info_outline_rounded,
            title: 'About App',
            onTap: () => _showPlaceholder('About App'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFDE8E8),
                foregroundColor: Colors.red.shade700,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: const BorderSide(color: Color(0xFFDCE5F2)),
        ),
        child: ListTile(
          leading: Icon(icon, color: primaryBlue),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: darkBlue,
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: onTap,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // DRAWER
  // ---------------------------------------------------------------------

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.landscape_rounded, size: 54, color: primaryBlue),
            const SizedBox(height: 4),
            const Text(
              'RoadFix',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.home_rounded, color: primaryBlue),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 0);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.description_outlined, color: primaryBlue),
              title: const Text('My Reports'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 1);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.location_on_outlined, color: primaryBlue),
              title: const Text('Map'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: primaryBlue),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                _showPlaceholder('Settings');
              },
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Safer Roads, A Better Nepal',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}