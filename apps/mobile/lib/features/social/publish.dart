import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_size_getter/image_size_getter.dart' as images;

import '../auth/components.dart';
import 'articles.dart';
import 'models.dart';
import 'social_state.dart';

Future<Uint8List> readPostPhoto(XFile file) async {
  const limit = 5 * 1024 * 1024;
  if (await file.length() > limit) throw const FormatException();
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty || bytes.length > limit) throw const FormatException();

  // Flutter web doesn't expose encoded ImageDescriptor dimensions. Check the
  // header before allocating pixels, then verify that Flutter can decode it.
  final info = images.ImageSizeGetter.getSizeResult(images.MemoryInput(bytes));
  final size = info.size;
  if ((info.decoder is! images.JpegDecoder &&
          info.decoder is! images.PngDecoder) ||
      size.width <= 0 ||
      size.height <= 0 ||
      size.width * size.height > 16000000) {
    throw const FormatException();
  }
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: 1000,
    allowUpscaling: false,
  );
  try {
    final frame = await codec.getNextFrame();
    frame.image.dispose();
  } finally {
    codec.dispose();
  }
  return bytes;
}

class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key, required this.city});
  final int city;
  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _topic = topics.first;
  String _cover = covers.first;
  Uint8List? _photo;
  bool _busy = false;
  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() => _busy = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(
            label: 'Photos',
            extensions: ['jpg', 'jpeg', 'png'],
            uniformTypeIdentifiers: ['public.jpeg', 'public.png'],
          ),
        ],
      );
      if (file == null) return;
      final bytes = await readPostPhoto(file);
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) {
        showNotice(
          context,
          'Choose a valid JPG or PNG up to 5 MB and 16 megapixels.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _publish() {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      showNotice(context, 'Add a title and your story.');
      return;
    }
    ref
        .read(postsProvider.notifier)
        .publish(
          title: _title.text,
          body: _body.text,
          topic: _topic,
          city: widget.city,
          cover: _cover,
          photo: _photo,
        );
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Publish an article', style: heading)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 44),
      children: [
        const Text('Local preview • Only you can see this post.'),
        const SizedBox(height: 20),
        TextField(
          controller: _title,
          maxLength: 90,
          decoration: const InputDecoration(
            labelText: 'Article title',
            border: OutlineInputBorder(),
          ),
        ),
        TextField(
          controller: _body,
          maxLength: 4000,
          minLines: 4,
          maxLines: 10,
          decoration: const InputDecoration(
            labelText: 'Your story',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: _topic,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Topic'),
          items: [
            for (final item in topics)
              DropdownMenuItem(value: item, child: Text(item)),
          ],
          onChanged: (v) => setState(() => _topic = v!),
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 2,
            child: Cover(_cover, photo: _photo),
          ),
        ),
        Row(
          children: [
            for (final item in covers)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Tooltip(
                    message: 'Use $item cover',
                    child: InkWell(
                      onTap: () => setState(() {
                        _cover = item;
                        _photo = null;
                      }),
                      child: SizedBox(height: 52, child: Cover(item)),
                    ),
                  ),
                ),
              ),
          ],
        ),
        TextButton.icon(
          onPressed: _busy ? null : _pick,
          icon: const Icon(Icons.image_outlined),
          label: const Text('Choose a photo'),
        ),
        const SizedBox(height: 12),
        PrimaryAction('Publish post', _busy ? null : _publish),
      ],
    ),
  );
}
