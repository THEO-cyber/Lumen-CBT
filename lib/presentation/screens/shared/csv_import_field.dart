import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A "Browse for file..." button paired with a paste-CSV [TextField]: lets
/// a teacher/admin pick a .csv file straight from disk via the native
/// file picker instead of only pasting its content, while still allowing
/// paste or manual edits afterward - either workflow ends up in the same
/// [controller], which the caller already reads when submitting.
class CsvImportField extends StatefulWidget {
  const CsvImportField({
    required this.controller,
    required this.labelText,
    this.maxLines = 8,
    super.key,
  });

  final TextEditingController controller;
  final String labelText;
  final int maxLines;

  @override
  State<CsvImportField> createState() => _CsvImportFieldState();
}

class _CsvImportFieldState extends State<CsvImportField> {
  String? _fileName;

  Future<void> _browse() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) return;

      var content = utf8.decode(bytes, allowMalformed: true);
      if (content.startsWith('﻿')) content = content.substring(1); // strip Excel's UTF-8 BOM

      if (!mounted) return;
      setState(() {
        widget.controller.text = content;
        _fileName = result.files.single.name;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.commonFilePickError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _browse,
              icon: const Icon(Icons.folder_open_outlined, size: 18),
              label: Text(l10n.commonBrowseForFile),
            ),
            if (_fileName != null) ...[
              const SizedBox(width: LumenSpacing.sm),
              Expanded(
                child: Text(
                  _fileName!,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: LumenSpacing.xs),
        TextField(
          controller: widget.controller,
          maxLines: widget.maxLines,
          decoration: InputDecoration(labelText: widget.labelText, alignLabelWithHint: true),
        ),
      ],
    );
  }
}
