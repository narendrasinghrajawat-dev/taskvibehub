
import 'package:flutter/material.dart';
import 'package:task_vibe_hub/core/config/remote_config_service.dart';

class RemoteConfigBanners extends StatelessWidget {
  const RemoteConfigBanners({
    super.key,
    required this.remoteConfig,
  });

  final RemoteConfigService remoteConfig;

  @override
  Widget build(BuildContext context) {

    final showMaintenance = remoteConfig.maintenanceMode;
    final bannerText = remoteConfig.welcomeBannerText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showMaintenance)
          Container(
            width: double.infinity,
            color: Colors.amber.shade800,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: const Text(
              'Maintenance mode is active. Some actions may be paused.',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        if (bannerText.isNotEmpty)
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.primaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              bannerText,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
      ],
    );
  }
}