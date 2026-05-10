import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/schedule_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⚡ CEB Power Tracker'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ScheduleProvider>().fetchSchedule(
                forceRefresh: true,
              );
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, provider, _) {
          // No area selected yet
          if (provider.selectedDistrict == null) {
            return _buildNoAreaSelected(context);
          }

          // Loading
          if (provider.state == LoadState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error with no cache
          if (provider.state == LoadState.error) {
            return _buildError(
              context,
              provider.errorMessage ?? 'Unknown error',
            );
          }

          // Loaded successfully
          return _buildScheduleView(context, provider);
        },
      ),
    );
  }

  Widget _buildNoAreaSelected(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Select your area to get started',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.settings),
            label: const Text('Go to Settings'),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<ScheduleProvider>().fetchSchedule(
                forceRefresh: true,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleView(BuildContext context, ScheduleProvider provider) {
    return RefreshIndicator(
      onRefresh: () => provider.fetchSchedule(forceRefresh: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Offline banner
          if (provider.errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.orange),
                  ),
                ],
              ),
            ),

          // Active cut banner
          if (provider.activeCut != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.red, size: 28),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Power Cut Active Now',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      Text(
                        'Ends at ${_formatTime(provider.activeCut!.endTime)}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Area info
          Text(
            '${provider.selectedArea}, ${provider.selectedDistrict}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),

          // Today's schedule
          Text(
            "Today's Schedule",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),

          if (provider.todayCuts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '✅ No power cuts scheduled for today!',
                style: TextStyle(color: Colors.green),
              ),
            )
          else
            ...provider.todayCuts.map((cut) => ScheduleCard(cut: cut)),

          const SizedBox(height: 24),

          // Tomorrow's schedule
          Text(
            "Tomorrow's Schedule",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),

          if (provider.tomorrowCuts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '✅ No power cuts scheduled for tomorrow!',
                style: TextStyle(color: Colors.green),
              ),
            )
          else
            ...provider.tomorrowCuts.map((cut) => ScheduleCard(cut: cut)),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
