import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/widgets/loading_overlay.dart';
import 'package:number_detectors/presentation/widgets/results_bottom_sheet.dart';
import 'package:number_detectors/presentation/widgets/use_case_selector.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _indexFromLocation(String location) {
    if (location.startsWith('/capture')) {
      return 1;
    }
    if (location.startsWith('/browser')) {
      return 2;
    }
    if (location.startsWith('/history')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFromLocation(location);
    final detections = ref.watch(detectionResultsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Number Detectors'),
        actions: [
          if (detections.isNotEmpty)
            IconButton(
              tooltip: 'Results list',
              onPressed: () => _showResultsSheet(context, detections),
              icon: const Icon(Icons.list_alt),
            ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: UseCaseSelector(),
              ),
            ),
          ),
          Expanded(child: widget.child),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          ref.read(detectionResultsProvider.notifier).state = const [];
          ref.read(ocrErrorProvider.notifier).state = null;
          switch (value) {
            case 0:
              context.go('/live');
            case 1:
              context.go('/capture');
            case 2:
              context.go('/browser');
            case 3:
              context.go('/history');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.videocam_outlined),
            selectedIcon: Icon(Icons.videocam),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_camera_outlined),
            selectedIcon: Icon(Icons.photo_camera),
            label: 'Capture',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Browser',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  void _showResultsSheet(BuildContext context, List<DetectedNumber> detections) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ResultsBottomSheet(
        detections: detections,
        onCopyAll: () {
          final text = detections.map((item) => item.processedValue).join('\n');
          ClipboardUtil.copy(text);
        },
      ),
    );
  }
}

void openDetailScreen(BuildContext context, DetectedNumber detection) {
  context.push('/detail', extra: detection);
}

Widget buildProcessingBanner(bool processing, String? error) {
  if (error != null) {
    return Container(
      width: double.infinity,
      color: Colors.red.shade100,
      padding: const EdgeInsets.all(12),
      child: Text(error, style: const TextStyle(color: Colors.red)),
    );
  }

  return LoadingOverlay(visible: processing);
}
