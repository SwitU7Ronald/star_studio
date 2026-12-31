import 'package:flutter/material.dart';
import '../../core/services/voice_catalog_service.dart';
import '../../core/theme/app_theme.dart';
import '../models/voice_item.dart';

class VoiceSearchDialog extends StatefulWidget {
  final ValueChanged<VoiceItem> onSelect;
  final int currentVoiceId;

  const VoiceSearchDialog({
    super.key,
    required this.onSelect,
    required this.currentVoiceId,
  });

  @override
  State<VoiceSearchDialog> createState() => _VoiceSearchDialogState();
}

class _VoiceSearchDialogState extends State<VoiceSearchDialog> {
  String _query = "";
  String _selectedCategory = "All";

  static const categories = [
    "All",
    "Indian & Latin",
    "Kick",
    "Snare",
    "Tom",
    "Hi-Hat",
    "Cymbal",
    "FX & Melodic",
    "Percussion"
  ];

  @override
  Widget build(BuildContext context) {
    final voices = VoiceCatalogService().allVoices;

    final filtered = voices.where((v) {
      final matchesCat = _selectedCategory == "All" || v.category.contains(_selectedCategory);
      final q = _query.toLowerCase().trim();
      final matchesQuery = q.isEmpty ||
          v.id.toString() == q ||
          v.name.toLowerCase().contains(q) ||
          v.shortName.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "BROWSE ROCKSTAR PAD20 PRO ADVANCED VOICES (1,050+)",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.primaryCyan),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  hintText: "Search instrument (e.g. Surdo, Tabla, Dholak, Snare, Cymbal)...",
                  prefixIcon: Icon(Icons.search, color: AppTheme.primaryCyan),
                ),
                onChanged: (val) => setState(() => _query = val),
              ),
              const SizedBox(height: 12),
              // Category filter pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    final isSel = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSel,
                        selectedColor: AppTheme.primaryCyan,
                        backgroundColor: AppTheme.surfaceLight,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.black : AppTheme.textSecondary,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          fontSize: 11,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedCategory = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          "No voices matching filter.",
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final v = filtered[idx];
                          final isCurrent = v.id == widget.currentVoiceId;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: isCurrent ? AppTheme.primaryCyan.withValues(alpha: 0.15) : AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isCurrent ? AppTheme.primaryCyan : AppTheme.border,
                                width: isCurrent ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                v.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              subtitle: Text(
                                "${v.shortName} | Category: ${v.category}",
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                              ),
                              leading: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  "#${v.id}",
                                  style: const TextStyle(
                                    color: AppTheme.accentAmber,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 11),
                                ),
                                onPressed: () {
                                  widget.onSelect(v);
                                  Navigator.of(context).pop();
                                },
                                child: const Text("Select"),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

