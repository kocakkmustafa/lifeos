import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/visual_progress_models.dart';
import '../../providers/health_provider.dart';

class PhotoUploadSheet extends ConsumerStatefulWidget {
  const PhotoUploadSheet({super.key});

  @override
  ConsumerState<PhotoUploadSheet> createState() => _PhotoUploadSheetState();
}

class _PhotoUploadSheetState extends ConsumerState<PhotoUploadSheet> {
  final _picker = ImagePicker();
  File? _imageFile;
  PhotoAngle _selectedAngle = PhotoAngle.front;
  PhotoPhase _selectedPhase = PhotoPhase.maintenance;
  final _notesController = TextEditingController();
  bool _isSaving = false;

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (_imageFile == null) return;
    
    setState(() => _isSaving = true);
    
    await ref.read(healthProvider.notifier).addPhotoLog(
      path: _imageFile!.path, 
      angle: _selectedAngle, 
      phase: _selectedPhase,
      notes: _notesController.text,
    );
    
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Log Physique Update', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          
          // Image Preview / Picker
          Expanded(
            child: GestureDetector(
              onTap: _imageFile == null ? () => _pickImage(ImageSource.gallery) : null,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  image: _imageFile != null ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.contain) : null,
                ),
                child: _imageFile == null 
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('Tap to upload photo', style: TextStyle(color: Colors.grey)),
                        TextButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Take Photo'),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned(
                          top: 8, right: 8,
                          child: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            style: IconButton.styleFrom(backgroundColor: Colors.black54),
                            onPressed: () => _pickImage(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Tags
          const Text('Angle', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<PhotoAngle>(
            segments: const [
              ButtonSegment(value: PhotoAngle.front, label: Text('Front')),
              ButtonSegment(value: PhotoAngle.side, label: Text('Side')),
              ButtonSegment(value: PhotoAngle.back, label: Text('Back')),
            ],
            selected: {_selectedAngle},
            onSelectionChanged: (s) => setState(() => _selectedAngle = s.first),
          ),
          
          const SizedBox(height: 16),
          const Text('Phase', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: PhotoPhase.values.map((p) {
              final isSelected = _selectedPhase == p;
              return ChoiceChip(
                label: Text(p.name.toUpperCase()),
                selected: isSelected,
                onSelected: (s) => setState(() => _selectedPhase = p),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes (Weight, Feeling...)',
              border: OutlineInputBorder(),
            ),
          ),
          
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: (_imageFile == null || _isSaving) ? null : _save,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            child: _isSaving 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Save & Analyze'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
