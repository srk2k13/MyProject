import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/services/auth_service.dart';
import '../../core/models/client.dart';
import '../../core/services/firestore_service.dart';
import '../../widgets/glass_widgets.dart';
import '../../core/theme/app_theme.dart';
import 'policy_list_screen.dart';
import 'due_premiums_screen.dart';
import 'settings/my_profile_screen.dart';
import 'messages/client_messages_screen.dart';
import 'quotes/daily_quotes_screen.dart';
import 'ai_chatbot/chatbot_screen.dart';
import 'client_presentation_viewer_screen.dart';
import '../auth/login_screen.dart';
import '../../core/services/presentation_service.dart';

// Reusable Policy Action Card Widget
class PolicyActionCard extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String title;
  final VoidCallback? onTap;

  const PolicyActionCard({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final isSmall = availableWidth < 120;

        // Responsive sizing - compact cards
        final padding = isSmall ? 12.0 : 16.0;
       
        final titleSpacing = isSmall ? 6.0 : 8.0;

        return GestureDetector(
          onTap: onTap,
          child: GlassCard(
            padding: EdgeInsets.all(padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
               Container(
  width: 64,
  height: 64,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: const Color(0xFFFFC72C), // LIC yellow
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.15),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  ),
  child: HugeIcon(
    icon: icon,
    color: const Color(0xFF003A8C), // LIC blue
    size: 32,
  ),
),


                SizedBox(height: titleSpacing),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: AppTheme.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Reusable Dashboard Card Widget
class DashboardCard extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String value;
  final String title;
  final VoidCallback onTap;

  const DashboardCard({
    Key? key,
    required this.icon,
    required this.value,
    required this.title,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // ≡ƒö╡ LIC Style Circle Icon
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              //  color: color,
                // LIC Yellow
              ),
              child: HugeIcon(
                icon: icon,
                color: Colors.white, // WHITE ICON
                size: 12,
              ),
            ),

            const SizedBox(height: 6),

            // Number
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1, 
              ),
            ),

            const SizedBox(height: 1),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                  height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  Client? _currentClient;
  String _clientName = '';
  String _profileImageUrl = '';
  int _activePoliciesCount = 0;
  int _premiumDueCount = 0;
  int _relationshipScore = 0;
  List<Map<String, dynamic>> _policies = [];
  bool _isLoading = true;
  String _userId = '';

  // Presentation state variables
  String _agentId = '';
  String _agentName = '';
  String _latestPresentationUrl = '';
  String _latestPresentationName = '';
  bool _isPresentationLoading = false;
  double? _presentationImageAspectRatio;

  @override
  void initState() {
    super.initState();
    _loadClientData();
  }

  Future<void> _loadClientData() async {
    try {
      print('[DEBUG] ClientHomeScreen._loadClientData() - Starting to load client data');

      final authService = Provider.of<AuthService>(context, listen: false);
      final firestore = FirestoreService();

      print('[DEBUG] ClientHomeScreen._loadClientData() - Getting current client');

      // Get current user ID (consistent with profile screen)
      final userId = await authService.getCurrentUserId();
      if (userId == null) {
        print('[WARN] ClientHomeScreen._loadClientData() - No current user ID found');
        _userId = '';
        _clientName = '';
        _profileImageUrl = '';
        if (mounted) {
          setState(() {});
        }
        return;
      }

      // Fetch client document directly from Firestore
      final clientDoc = await FirebaseFirestore.instance.collection('clients').doc(userId).get();
      if (clientDoc.exists) {
        final data = clientDoc.data() as Map<String, dynamic>;
        _clientName = data['fullName'] ?? data['full_name'] ?? data['Client Name'] ?? '';
        _profileImageUrl = data['profileImageUrl'] ?? '';
        _agentId = data['agent_id'] ?? data['agentId'] ?? '';
        _userId = userId;
        print('[DEBUG] ClientHomeScreen._loadClientData() - Client found: $userId - $_clientName');
        print('[DEBUG] ClientHomeScreen._loadClientData() - Retrieved profileImageUrl from clients doc $userId: $_profileImageUrl');
        print('[DEBUG] ClientHomeScreen._loadClientData() - Retrieved agent_id: $_agentId');

        if (_agentId.isNotEmpty && _agentName.isEmpty) {
          try {
            final agentDoc = await FirebaseFirestore.instance.collection('agents').doc(_agentId).get();
            if (agentDoc.exists) {
              _agentName = (agentDoc.data() as Map<String, dynamic>)['name'] ?? '';
              print('[DEBUG] ClientHomeScreen._loadClientData() - Retrieved agent name: $_agentName');
            }
          } catch (e) {
            print('[DEBUG] ClientHomeScreen._loadClientData() - Failed to load agent name: $e');
          }
        }
      } else {
        print('[WARN] ClientHomeScreen._loadClientData() - Client document not found for user: $userId');
        _clientName = '';
        _profileImageUrl = '';
        _agentId = '';
      }

      // Get current client for other operations
      _currentClient = await authService.getCurrentClient();

      if (_currentClient != null) {
        // Trigger UI update to show client name immediately
        if (mounted) {
          setState(() {});
        }

        // Debug client data
        print('[DEBUG] ClientHomeScreen._loadClientData() - Running debug check for client data');
        await firestore.debugClientData(_currentClient!.id);

        // Load policies with efficient query
        print('[DEBUG] ClientHomeScreen._loadClientData() - Loading policies for client: ${_currentClient!.id}');
        final policiesSnapshot = await firestore.getPoliciesByClient(_currentClient!.id);
        print('[DEBUG] ClientHomeScreen._loadClientData() - Found ${policiesSnapshot.docs.length} policy documents');

        _policies = policiesSnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;

          // Use snake_case field names as stored in Firestore
          final policyNumber = data['policy_number'] ?? data['policyNumber'] ?? data['Policy Number'] ?? 'Unknown';
          final status = data['status'] ?? data['Policy Status'] ?? 'unknown';
          final premiumAmount = (data['premium_amount'] as num?)?.toDouble() ?? (data['premiumAmount'] as num?)?.toDouble() ?? (data['Premium Amount'] as num?)?.toDouble() ?? 0.0;
          final premiumFrequency = data['premium_frequency'] ?? data['premiumFrequency'] ?? data['Premium Frequency'] ?? 'year';
          final nextDueDate = data['next_due_date'] ?? data['nextDueDate'] ?? data['Premium Due Date'];

          print('[DEBUG] ClientHomeScreen._loadClientData() - Processing policy ${doc.id}: policyNumber=$policyNumber, status=$status, premiumAmount=$premiumAmount');

          // Normalize the data structure
          return {
            'id': doc.id,
            'policyNumber': policyNumber,
            'status': status.toString().toLowerCase(),
            'premiumAmount': premiumAmount,
            'premiumFrequency': premiumFrequency.toString().toLowerCase(),
            'nextDueDate': nextDueDate is Timestamp
                ? (nextDueDate as Timestamp).toDate()
                : nextDueDate is String
                    ? DateTime.parse(nextDueDate)
                    : null,
            'policyType': data['policy_type'] ?? data['policyType'] ?? data['Policy Type'] ?? 'Unknown',
            'sumAssured': (data['sum_assured'] as num?)?.toDouble() ?? (data['sumAssured'] as num?)?.toDouble() ?? 0.0,
            'startDate': data['start_date'] is Timestamp
                ? (data['start_date'] as Timestamp).toDate()
                : data['startDate'] is Timestamp
                    ? (data['startDate'] as Timestamp).toDate()
                    : data['Policy Start Date'],
            'maturityDate': data['maturity_date'] is Timestamp
                ? (data['maturity_date'] as Timestamp).toDate()
                : data['maturityDate'] is Timestamp
                    ? (data['maturityDate'] as Timestamp).toDate()
                    : data['Maturity Date'],
            'description': data['description'] ?? '',
            // Include original data for compatibility
            ...data,
          };
        }).toList();

        print('[DEBUG] ClientHomeScreen._loadClientData() - Processed ${_policies.length} policies');

        // Calculate active policies count from actual policy data
        _activePoliciesCount = _policies.where((policy) => policy['status']?.toLowerCase() == 'active').length;
        print('[DEBUG] ClientHomeScreen._loadClientData() - Active policies count: $_activePoliciesCount');

        // Load premium due count from premium_reminders collection
        print('[DEBUG] ClientHomeScreen._loadClientData() - Loading premium due count');
        if (_policies.isNotEmpty) {
          final policyIds = _policies.map((policy) => policy['id'] as String).toList();
          final premiumRemindersSnapshot = await FirebaseFirestore.instance
              .collection('premium_reminders')
              .where('policyId', whereIn: policyIds)
              .where('status', isEqualTo: 'pending')
              .get();

          _premiumDueCount = premiumRemindersSnapshot.docs.length;
          print('[DEBUG] ClientHomeScreen._loadClientData() - Premium due count: $_premiumDueCount');
        } else {
          _premiumDueCount = 0;
          print('[DEBUG] ClientHomeScreen._loadClientData() - No policies found, premium due count: $_premiumDueCount');
        }


        // Fetch dashboard data including relationship score
        final dashboardData = await FirestoreService().getClientDashboardData(_userId);
        _relationshipScore = dashboardData['relationshipScore'] ?? 0;

        // Trigger final UI update with all loaded data
        if (mounted) {
          setState(() {});
        }

        // Load latest presentation after client data is loaded
        if (_agentId.isNotEmpty) {
          _loadLatestPresentation(_agentId);
        }
      } else {
        print('[WARN] ClientHomeScreen._loadClientData() - No current client found');
        _currentClient = null;
        _clientName = '';
        _profileImageUrl = '';
        _activePoliciesCount = 0;
        _premiumDueCount = 0;
        _policies = [];

        // Trigger UI update for no client state
        if (mounted) {
          setState(() {});
        }
      }

      print('[DEBUG] ClientHomeScreen._loadClientData() - Client data loading completed successfully');
    } catch (e, stackTrace) {
      print('[ERROR] ClientHomeScreen._loadClientData() - Failed to load client data: $e');
      print('[ERROR] Stack trace: $stackTrace');

      // Set default values on error to prevent app from being stuck in loading state
      _activePoliciesCount = 0;
      _premiumDueCount = 0;
      _policies = [];
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadLatestPresentation(String agentId) async {
    if (!mounted) return;

    try {
      // Debug Firebase project and agentId
      final firestore = FirebaseFirestore.instance;
      print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Firebase project ID: ${firestore.app.options.projectId}');
      print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Loading latest presentation for agent: $agentId');
      setState(() => _isPresentationLoading = true);

      // Use PresentationService for robust loading with fallback
      final result = await PresentationService().getPresentationsByAgent(
        agentId,
        status: 'delivered', // Only show delivered presentations to clients
        limit: 1,
      );

      print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Service returned ${result.docs.length} documents');

      if (result.docs.isEmpty) {
        print('[WARN] ClientHomeScreen._loadLatestPresentation() - No presentations found in Firestore for agent: $agentId');
      }

      if (result.docs.isNotEmpty) {
        final presentationDoc = result.docs.first;
        final presentationData = presentationDoc.data() as Map<String, dynamic>;

        // Debug document details
        print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Document ID: ${presentationDoc.id}');
        print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Full document data: $presentationData');
        print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Document keys: ${presentationData.keys.toList()}');

        // Try different possible field names for downloadUrl
        String? downloadUrl = presentationData['downloadUrl'];

        // Check for nested customization object structure
        if (downloadUrl == null || downloadUrl.isEmpty) {
          final customization = presentationData['customization'];
          if (customization != null && customization is Map<String, dynamic>) {
            downloadUrl = customization['downloadUrl'];
            if (downloadUrl != null && downloadUrl.isNotEmpty) {
              print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Found downloadUrl in customization object: ${downloadUrl.substring(0, downloadUrl.length > 50 ? 50 : downloadUrl.length)}...');
            }
          }
        }

        // Check for common variations if downloadUrl is still not found
        if (downloadUrl == null || downloadUrl.isEmpty) {
          print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - downloadUrl not found, checking variations...');

          // Check common field name variations at root level
          final possibleFields = ['downloadUrl', 'download_url', 'url', 'fileUrl', 'file_url', 'presentationUrl', 'presentation_url'];
          for (final field in possibleFields) {
            final value = presentationData[field];
            if (value != null && value is String && value.isNotEmpty) {
              print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Found URL in field "$field": ${value.substring(0, value.length > 50 ? 50 : value.length)}...');
              downloadUrl = value;
              break;
            }
          }

          // Also check inside customization object for variations
          if (downloadUrl == null || downloadUrl.isEmpty) {
            final customization = presentationData['customization'];
            if (customization != null && customization is Map<String, dynamic>) {
              for (final field in possibleFields) {
                final value = customization[field];
                if (value != null && value is String && value.isNotEmpty) {
                  print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Found URL in customization."$field": ${value.substring(0, value.length > 50 ? 50 : value.length)}...');
                  downloadUrl = value;
                  break;
                }
              }
            }
          }
        }

        if (downloadUrl != null && downloadUrl.isNotEmpty) {
          print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Using downloadUrl: ${downloadUrl.substring(0, downloadUrl.length > 50 ? 50 : downloadUrl.length)}...');

          // Extract presentation name from document or use default
          final String presentationName = presentationData['name'] ?? presentationData['title'] ?? presentationData['fileName'] ?? 'Latest Presentation';

          // Fetch agent name if not already loaded
          if (_agentName.isEmpty && agentId.isNotEmpty) {
            try {
              final agentDoc = await firestore.collection('agents').doc(agentId).get();
              if (agentDoc.exists) {
                final agentData = agentDoc.data() as Map<String, dynamic>;
                _agentName = agentData['name'] ?? '';
                print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - Retrieved agent name: $_agentName');
              }
            } catch (e) {
              print('[ERROR] ClientHomeScreen._loadLatestPresentation() - Failed to fetch agent name: $e');
            }
          }

          if (mounted) {
            setState(() {
              _latestPresentationUrl = downloadUrl!;
              _latestPresentationName = presentationName;
              _isPresentationLoading = false;
            });

            // Calculate image aspect ratio
            _calculateImageAspectRatio(downloadUrl!);
          }
          return;
        } else {
          print('[WARN] ClientHomeScreen._loadLatestPresentation() - Presentation document found but no valid downloadUrl field found in any variation');
          print('[WARN] ClientHomeScreen._loadLatestPresentation() - Checked fields: downloadUrl, download_url, url, fileUrl, file_url, presentationUrl, presentation_url');
        }
      } else {
        print('[DEBUG] ClientHomeScreen._loadLatestPresentation() - No presentations found for agent: $agentId');
      }

      // If we reach here, no presentation was found
      if (mounted) {
        setState(() {
          _latestPresentationUrl = '';
          _latestPresentationName = '';
          _isPresentationLoading = false;
          _presentationImageAspectRatio = null;
        });
      }
    } catch (e, stackTrace) {
      print('[ERROR] ClientHomeScreen._loadLatestPresentation() - Failed to load latest presentation: $e');
      print('[ERROR] Stack trace: $stackTrace');

      if (mounted) {
        setState(() {
          _latestPresentationUrl = '';
          _latestPresentationName = '';
          _isPresentationLoading = false;
          _presentationImageAspectRatio = null;
        });
      }
    }
  }

  Future<void> _calculateImageAspectRatio(String imageUrl) async {
    try {
      final NetworkImage networkImage = NetworkImage(imageUrl);
      final ImageStream stream = networkImage.resolve(const ImageConfiguration());

      stream.addListener(ImageStreamListener((ImageInfo info, bool synchronousCall) {
        final double aspectRatio = info.image.width / info.image.height;
        if (mounted) {
          setState(() {
            _presentationImageAspectRatio = aspectRatio;
          });
        }
      }));
    } catch (e) {
      print('[ERROR] ClientHomeScreen._calculateImageAspectRatio - Failed to calculate aspect ratio: $e');
      // Fallback to a reasonable default aspect ratio if calculation fails
      if (mounted) {
        setState(() {
          _presentationImageAspectRatio = 2.2; // Default landscape ratio
        });
      }
    }
  }

  String _extractPresentationName(String fileName, String presentationId) {
    // Try to extract a readable name from the file name
    // Remove file extension
    final nameWithoutExtension = fileName.split('.').first;

    // If the file name is generic like "presentation.pdf", use presentation ID as fallback
    if (nameWithoutExtension.toLowerCase().contains('presentation') ||
        nameWithoutExtension.toLowerCase().contains('file') ||
        nameWithoutExtension.length < 3) {
      return 'Presentation ${presentationId.substring(0, 8)}';
    }

    // Capitalize first letter and return
    return nameWithoutExtension[0].toUpperCase() + nameWithoutExtension.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return OrientationBuilder(
      builder: (context, orientation) {
        return Scaffold(
          appBar: GlassAppBar(
            title: _getAppBarTitle(),
            actions: [
              StreamBuilder<int>(
                stream: FirestoreService().streamClientUnreadCount(_userId),
                builder: (context, snapshot) {
                  final unreadCount = snapshot.data ?? 0;
                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_none, color: Colors.black),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ClientMessagesScreen(),
                            ),
                          );
                        },
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              IconButton(
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedLogout01,
                  color: Colors.black,
                  size: 24,
                ),
                onPressed: _handleLogout,
              ),
            ],
          ),
          body: LiquidGradientBackground(
            child: SafeArea(
              bottom: false, // Let Scaffold handle bottom navigation bar spacing
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          _getHorizontalPadding(orientation),
                          16,
                          _getHorizontalPadding(orientation),
                          _getBottomPadding() + 30, // Additional padding for taller FAB and nav bar
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 120, // Ensure minimum height accounting for FAB
                              ),
                              child: _buildResponsiveTabContent(orientation),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomNavigationBar(),
          floatingActionButton: Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedHome01,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () {
                // Home button - stay on current screen (ClientHomeScreen)
                // No navigation needed as we're already on home
              },
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        );
      },
    );
  }

  Widget _buildStatCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final isSmall = constraints.maxWidth < 150;
      final double iconSize = isSmall ? 32.0 : 40.0;
      final double padding = isSmall ? 16.0 : 20.0;

      return GlassCard(
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: color,
                  size: iconSize * 0.6,
                ),
              ),
            ),
            SizedBox(height: isSmall ? 8 : 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTheme.headlineMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
              ),
            ),
            SizedBox(height: isSmall ? 2 : 4),
            Text(
              title,
              style: AppTheme.bodySmall.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    },
  );
}



  String _getAppBarTitle() {
    // Always show policies/home screen now
    return 'Agent Mitra';
  }

  double _getBottomPadding() {
    // Scaffold automatically handles bottom navigation bar spacing
    // Only account for safe area, let Scaffold handle nav bar
    return MediaQuery.of(context).padding.bottom + 8.0;
  }

  double _getHorizontalPadding(Orientation orientation) {
    // Responsive horizontal padding based on screen width and orientation
    final screenWidth = MediaQuery.of(context).size.width;
    if (orientation == Orientation.landscape || screenWidth > 600) {
      // More padding on larger screens for better readability
      return screenWidth > 1200 ? 32.0 : 24.0;
    }
    return screenWidth < 360 ? 12.0 : 16.0;
  }

  Widget _buildResponsiveTabContent(Orientation orientation) {
    if (orientation == Orientation.landscape) {
      return _buildLandscapeTabContent();
    }
    return _buildTabContent();
  }

  Widget _buildLandscapeTabContent() {
    return _buildTabContent();
  }

  Widget _buildLandscapeStatsCard() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
         Row(
  children: [
    DashboardCard(
      icon: HugeIcons.strokeRoundedShield01,
      value: '$_activePoliciesCount',
      title: "Active Policies",
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const PolicyListScreen(),
          ),
        );
      },
    ),
    const SizedBox(width: 20),
    DashboardCard(
      icon: HugeIcons.strokeRoundedCalendar01,
      value: '$_premiumDueCount',
      title: "Premiums Due",
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const DuePremiumsScreen(),
          ),
        );
      },
    ),
  ],
),

          const SizedBox(height: 24),
        

        ],
      ),
    );
  }

  Widget _buildTabContent() {
    // Only show policies tab content - other tabs navigate to separate screens
    return _buildPoliciesTab();
  }

  Widget _buildPoliciesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Header
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _profileImageUrl.isNotEmpty ? null : AppTheme.primaryGradient,
                  image: _profileImageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(_profileImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _profileImageUrl.isEmpty
                    ? HugeIcon(
                        icon: HugeIcons.strokeRoundedUser,
                        color: Colors.white,
                        size: 30,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      _clientName.isNotEmpty ? _clientName : 'Client',
                      style: AppTheme.headlineSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_agentName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          '(Agent: $_agentName)',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        _buildRelationshipScoreCard(),
        const SizedBox(height: 24),
        
        // AI Assistant Banner
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChatbotScreen()),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedAiNetwork,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ask AgentMitra AI',
                        style: AppTheme.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StreamBuilder<List<String>>(
                        stream: FirestoreService().getTopFAQCategories().asStream(),
                        builder: (context, snapshot) {
                          final trending = snapshot.data?.firstOrNull ?? 'Insurance queries';
                          return Text(
                            'Trending: $trending',
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Presentation Preview Card
        if (_isPresentationLoading)
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                ),
              ),
            ),
          )
        else if (_latestPresentationUrl.isNotEmpty)
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ClientPresentationViewerScreen(
                    presentationUrl: _latestPresentationUrl,
                    presentationName: _latestPresentationName,
                  ),
                ),
              );
            },
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Latest Presentation',
                              style: AppTheme.titleLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_agentName.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'by Agent $_agentName',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedArrowRight01,
                        color: Colors.white.withOpacity(0.7),
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
               ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Container(
    width: double.infinity,
    height: _presentationImageAspectRatio != null
        ? MediaQuery.of(context).size.width / _presentationImageAspectRatio!
        : 200, // Fallback height while loading
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Image.network(
      _latestPresentationUrl,
      fit: BoxFit.contain,
      width: double.infinity,
      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                : null,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white70),
          ),
        );
      },
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
          return Center(
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedImage01,
              color: Colors.white54,
              size: 48,
            ),
          );
      },
    ),
  ),
),


                ],
              ),
            ),
          ),

        if (_latestPresentationUrl.isNotEmpty || _isPresentationLoading)
          const SizedBox(height: 24),

        // Dashboard Summary Cards
        LayoutBuilder(
          builder: (context, constraints) {
            // Responsive grid: 2 columns on mobile, 4 on larger screens
            final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            final spacing = constraints.maxWidth > 600 ? 20.0 : 16.0;
            final aspectRatio = constraints.maxWidth > 600 ? 1.0 : 1.2;

            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              childAspectRatio: aspectRatio,
              children: [
                DashboardCard(
                  icon: HugeIcons.strokeRoundedShield01,
                  title: 'Active Policies',
                  value: '$_activePoliciesCount',


                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PolicyListScreen(),
                      ),
                    );
                  },
                ),
               DashboardCard(
                  icon: HugeIcons.strokeRoundedCalendar01,
                  title: 'Premiums Due',
                  value: '$_premiumDueCount',

                  onTap: () {
                    Navigator.of(context).push(
                     MaterialPageRoute(
                        builder: (context) => const DuePremiumsScreen(),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 32),

        // Daily Quote Display Banner
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const DailyQuotesScreen(),
              ),
            );
          },
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today's Thought",
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white.withOpacity(0.7),
                      size: 24,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Daily Quote will appear here',
                  style: AppTheme.bodyLarge.copyWith(
                    color: Colors.white.withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap to view all quotes',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Agent Messages Preview Banner
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ClientMessagesScreen(),
              ),
            );
          },
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Agent Messages',
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white.withOpacity(0.7),
                      size: 24,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                StreamBuilder<Map<String, dynamic>?>(
                  stream: FirestoreService().streamLatestChat(_userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white70));
                    }
                    
                    final lastMessage = snapshot.data?['lastMessage'] ?? 'No messages yet';
                    
                    return Text(
                      lastMessage,
                      style: AppTheme.bodyLarge.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: lastMessage != 'No messages yet' ? FontWeight.w500 : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    );
                  }
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap to view all messages',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }







 Widget _buildBottomNavigationBar() {
  return BottomAppBar(
    shape: const CircularNotchedRectangle(),
    notchMargin: 8,
    elevation: 8,
    color: Colors.white.withOpacity(0.95),
    child: SizedBox(
      height: 90, // Increased height to prevent overflow
      child: Stack(
        children: [
          // Policies - close to left corner
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            child: _buildNavItem(
              icon: HugeIcons.strokeRoundedShield01,
              label: "Policies",
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const PolicyListScreen(),
                  ),
                );
              },
            ),
          ),

          // Chat - towards center from left
          Positioned(
            left: MediaQuery.of(context).size.width * 0.25 - 25, // Position based on screen width
            top: 0,
            bottom: 0,
            child: StreamBuilder<int>(
              stream: FirestoreService().streamClientUnreadCount(_userId),
              builder: (context, snapshot) {
                final unreadCount = snapshot.data ?? 0;
                return _buildBadge(
                  unreadCount,
                  _buildNavItem(
                    icon: HugeIcons.strokeRoundedMessage01,
                    label: "Chat",
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ClientMessagesScreen(),
                        ),
                      );
                    },
                  ),
                );
              }
            ),
          ),

          // Quotes - towards center from right
          Positioned(
            right: MediaQuery.of(context).size.width * 0.25 - 25, // Position based on screen width
            top: 0,
            bottom: 0,
            child: _buildNavItem(
              icon: HugeIcons.strokeRoundedQuoteUp,
              label: "Quotes",
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DailyQuotesScreen(),
                  ),
                );
              },
            ),
          ),

          // Settings - close to right corner
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: _buildNavItem(
              icon: HugeIcons.strokeRoundedSettings01,
              label: "Settings",
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const MyProfileScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildNavItem({
  required List<List<dynamic>> icon,
  required String label,
  required VoidCallback onPressed,
}) {
  return InkWell(
    onTap: onPressed,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HugeIcon(
            icon: icon,
            color: AppTheme.primaryBlue,
            size: 20, // Slightly smaller to fit better
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.primaryBlue,
                fontSize: 9, // Smaller font to prevent overflow
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildBadge(int count, Widget child) {
  if (count == 0) return child;
  return Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        right: -4,
        top: -4,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          constraints: const BoxConstraints(
            minWidth: 16,
            minHeight: 16,
          ),
          child: Text(
            count > 9 ? '9+' : '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ],
  );
}

  Widget _buildRelationshipScoreCard() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Relationship Score',
                    style: AppTheme.titleLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your ranking with Agent Mitra',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.successGreen.withOpacity(0.5)),
                ),
                child: Text(
                  _relationshipScore >= 80 ? 'Elite' : _relationshipScore >= 50 ? 'Valued' : 'Growing',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.successGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: _relationshipScore / 100,
                  strokeWidth: 10,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _relationshipScore >= 80 ? AppTheme.successGreen : AppTheme.primaryBlue,
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    '$_relationshipScore',
                    style: AppTheme.headlineMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'of 100',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}

// Client Policies Screen - Main policies hub
class ClientPoliciesScreen extends StatelessWidget {
  const ClientPoliciesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Scaffold(
          
          appBar: GlassAppBar(
            title: 'Policies',
            leading: IconButton(
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft01,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: LiquidGradientBackground(
            child: SafeArea(
              bottom: false, // Let Scaffold handle bottom navigation bar spacing
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.of(context).size.width;
                      final horizontalPadding = orientation == Orientation.landscape || screenWidth > 600
                          ? (screenWidth > 1200 ? 32.0 : 24.0)
                          : (screenWidth < 360 ? 12.0 : 16.0);

                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          16,
                          horizontalPadding,
                          MediaQuery.of(context).padding.bottom + 16,
                        ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Policy Management',
                          style: AppTheme.headlineSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage your insurance policies and payments',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            PolicyActionCard(
                              icon: HugeIcons.strokeRoundedListView,
                              title: 'Policy List',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const PolicyListScreen(),
                                ),
                              ),
                            ),
                            PolicyActionCard(
                              icon: HugeIcons.strokeRoundedFile01,
                              title: 'Policy Details',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const PolicyListScreen(),
                                ),
                              ),
                            ),


                          ],
                        ),
                        const SizedBox(height: 32),
                        GlassCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedInformationCircle,
                                color: AppTheme.primaryBlue,
                                size: 32,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Need Help?',
                                style: AppTheme.titleLarge.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Contact your agent for policy assistance or premium payment guidance.',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                    },
                  );
                },
              ),
            ),
          ),

floatingActionButton: Container(
  height: 70,
  width: 70,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: AppTheme.primaryBlue,
    boxShadow: [
      BoxShadow(
        color: AppTheme.primaryBlue.withOpacity(0.4),
        blurRadius: 10,
        spreadRadius: 2,
      ),
    ],
  ),
  child: IconButton(
    icon: HugeIcon(
      icon: HugeIcons.strokeRoundedHome01,
      color: Colors.white,
      size: 28,
    ),
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const ClientHomeScreen(),
        ),
      );
    },
  ),
),

floatingActionButtonLocation:
    FloatingActionButtonLocation.centerDocked,


        );
      },
    );
  }

}
