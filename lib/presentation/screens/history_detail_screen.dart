import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/capture_history_record.dart';
import 'package:number_detectors/presentation/providers/bootstrap_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/screens/app_shell.dart';
import 'package:number_detectors/presentation/widgets/detection_overlay.dart';

class HistoryDetailScreen extends ConsumerStatefulWidget {
  const HistoryDetailScreen({super.key, required this.recordId});

  final String recordId;

  @override
  ConsumerState<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends ConsumerState<HistoryDetailScreen> {
  CaptureHistoryRecord? _record;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final record =
        await ref.read(historyRepositoryProvider).getById(widget.recordId);
    if (mounted) {
      setState(() {
        _record = record;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final record = _record;
    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Record not found')),
      );
    }

    final detections = record.detections.map((item) => item.toDetected()).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => ClipboardUtil.copy(
              detections.map((item) => item.processedValue).join('\n'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await ref.read(historyRepositoryProvider).delete(record.id);
              ref.read(historyRefreshProvider.notifier).state++;
              if (context.mounted) {
                context.pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: record.imageWidth / record.imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(record.primaryImagePath),
                    fit: BoxFit.contain,
                  ),
                  DetectionOverlay(
                    imageSize: Size(record.imageWidth, record.imageHeight),
                    detections: detections,
                    onTapDetection: (detection) =>
                        openDetailScreen(context, detection),
                    onCopyDetection: (detection) =>
                        ClipboardUtil.copy(detection.processedValue),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${record.useCaseName} • ${record.mode.name.toUpperCase()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (record.liveSessionFrames.isNotEmpty) ...[
            Text(
              'Live session frames',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: record.liveSessionFrames.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final frame = record.liveSessionFrames[index];
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(frame.imagePath),
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Frame ${frame.frameIndex + 1}'),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
