import 'package:flutter/material.dart';

import '../services/post_service.dart';

/// Tampilan error + tombol "Coba Lagi".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  String get _message => error is ApiException
      ? (error as ApiException).message
      : 'Terjadi kesalahan tak terduga. Coba lagi.';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.error.withAlpha(28),
              ),
              child: Icon(Icons.wifi_off_rounded, size: 56, color: scheme.error),
            ),
            const SizedBox(height: 18),
            Text(
              'Gagal memuat data',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(_message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
