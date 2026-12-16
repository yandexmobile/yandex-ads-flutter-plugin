/*
 * This file is a part of the Yandex Advertising Network
 *
 * Version for Flutter (C) 2026 YANDEX
 *
 * You may not use this file except in compliance with the License.
 * You may obtain a copy of the License at https://legal.yandex.com/partner_ch/
 */

import 'package:flutter/material.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

class AdAudioPage extends StatefulWidget {
  const AdAudioPage({super.key});

  @override
  State<AdAudioPage> createState() => _AdAudioPageState();
}

class _AdAudioPageState extends State<AdAudioPage> {
  final _controller = YandexAds.adVolumeController;
  bool? _isMuted;
  double? _volume;
  double? _draftVolume;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _update();
  }

  Future<void> _update([Future<void> Function()? change]) async {
    setState(() => _busy = true);
    try {
      await change?.call();
      final isMuted = await _controller.isMuted;
      final volume = await _controller.volume;
      if (mounted) {
        setState(() {
          _isMuted = isMuted;
          _volume = volume;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMuted = _isMuted;
    final volume = _draftVolume ?? _volume;
    return Scaffold(
      appBar: AppBar(title: const Text('Ad audio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Sets the initial sound for native video ads when playback is '
            'prepared.',
          ),
          if (_error != null) Text(_error!),
          if (isMuted != null) Text(isMuted ? 'Muted' : 'Unmuted'),
          ElevatedButton(
            onPressed:
                _busy ? null : () => _update(() => _controller.setMuted(true)),
            child: const Text('Mute ads'),
          ),
          ElevatedButton(
            onPressed:
                _busy ? null : () => _update(() => _controller.setMuted(false)),
            child: const Text('Unmute ads'),
          ),
          if (volume != null) ...[
            Text('Set ad volume: ${(volume * 100).round()}%'),
            Slider(
              value: volume,
              divisions: 100,
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _draftVolume = value),
            ),
            ElevatedButton(
              onPressed: _busy
                  ? null
                  : () => _update(() async {
                        await _controller.setVolume(volume);
                        _draftVolume = null;
                      }),
              child: const Text('Apply volume'),
            ),
          ],
          const Text('Volume is preserved while muted.'),
        ],
      ),
    );
  }
}
