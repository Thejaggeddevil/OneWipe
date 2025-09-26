import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../config/app_config.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../device/presentation/bloc/device_bloc.dart';
import '../../../wipe/presentation/bloc/wipe_bloc.dart';
import '../../../certificate/presentation/bloc/certificate_bloc.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_overview_card.dart';
import '../widgets/recent_activity_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<DeviceBloc>().add(LoadDevices());
    context.read<CertificateBloc>().add(LoadCertificates());
    // Load recent activity would be handled by respective blocs
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildWelcomeSection(context),
                const SizedBox(height: 24),
                _buildQuickActions(context),
                const SizedBox(height: 24),
                _buildStatsOverview(context),
                const SizedBox(height: 24),
                _buildRecentActivity(context),
                const SizedBox(height: 24),
                _buildComplianceStatus(context),
                const SizedBox(height: 80), // Bottom padding for navigation
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                MdiIcons.shield,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Secure Data Wipe',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'NIST Compliant • Blockchain Verified',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(MdiIcons.qrcodeScan),
          tooltip: 'Scan QR Code',
          onPressed: () {
            // TODO: Implement QR scanner for certificate verification
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('QR Scanner coming soon!')),
            );
          },
        ),
        IconButton(
          icon: Icon(MdiIcons.bell),
          tooltip: 'Notifications',
          onPressed: () {
            // TODO: Implement notifications
          },
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, MMMM d, y');
    
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good ${_getGreeting()}!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatter.format(now),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor.withOpacity(0.2),
                      Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getGreetingIcon(),
                  size: 32,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Ready to securely wipe your devices with industry-standard compliance.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: MdiIcons.harddisk,
                title: 'Scan Devices',
                subtitle: 'Find connected storage',
                onTap: () => context.goToDevices(),
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: MdiIcons.deleteForever,
                title: 'Start Wipe',
                subtitle: 'Secure data removal',
                onTap: () => context.goToWipe(),
                color: const Color(0xFFFF6B35),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: MdiIcons.certificate,
                title: 'Certificates',
                subtitle: 'View & verify',
                onTap: () => context.goToCertificates(),
                color: const Color(0xFF2EA043),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: MdiIcons.qrcodeScan,
                title: 'Verify QR',
                subtitle: 'Scan certificate',
                onTap: () => context.goToVerifyCertificate(),
                color: const Color(0xFF9C27B0),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsOverview(BuildContext context) {
    return BlocBuilder<DeviceBloc, DeviceState>(
      builder: (context, deviceState) {
        return BlocBuilder<CertificateBloc, CertificateState>(
          builder: (context, certState) {
            final deviceCount = deviceState is DevicesLoaded ? deviceState.devices.length : 0;
            final certCount = certState is CertificatesLoaded ? certState.certificates.length : 0;
            
            return StatsOverviewCard(
              stats: [
                StatItem(
                  icon: MdiIcons.harddisk,
                  label: 'Connected Devices',
                  value: '$deviceCount',
                  color: Theme.of(context).primaryColor,
                ),
                StatItem(
                  icon: MdiIcons.certificate,
                  label: 'Certificates',
                  value: '$certCount',
                  color: const Color(0xFF2EA043),
                ),
                StatItem(
                  icon: MdiIcons.deleteForever,
                  label: 'Wipes Completed',
                  value: '${certCount}', // Assuming 1:1 ratio for demo
                  color: const Color(0xFFFF6B35),
                ),
                StatItem(
                  icon: MdiIcons.shield,
                  label: 'Compliance',
                  value: '100%',
                  color: const Color(0xFF9C27B0),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => context.goToWipeHistory(),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const RecentActivityCard(),
      ],
    );
  }

  Widget _buildComplianceStatus(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                MdiIcons.checkCircle,
                color: const Color(0xFF2EA043),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Compliance Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConfig.supportedStandards.map((standard) {
              return StatusChip(
                label: standard,
                status: StatusChipType.success,
                icon: MdiIcons.shield,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'All wipe operations are compliant with industry standards and regulations.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return MdiIcons.weatherSunny;
    if (hour < 17) return MdiIcons.weatherPartlyCloudy;
    return MdiIcons.weatherNight;
  }
}