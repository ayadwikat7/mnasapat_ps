import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mnaspat_ps/models/event_share_model.dart';
import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/services/event_share_service.dart';

class EventSharesBottomSheet extends StatefulWidget {
  final int eventId;
  final String lang;

  const EventSharesBottomSheet({
    super.key,
    required this.eventId,
    required this.lang,
  });

  @override
  State<EventSharesBottomSheet> createState() => _EventSharesBottomSheetState();
}

class _EventSharesBottomSheetState extends State<EventSharesBottomSheet> {
  final EventShareService _service = EventShareService();
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  List<EventShareModel> _shares = [];

  File? _selectedImage;
  bool _isLoading = true;
  bool _isPosting = false;
  String? _errorMessage;

  bool get _isArabic => widget.lang == 'ar';

  @override
  void initState() {
    super.initState();
    _loadShares();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadShares() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.getSharesByEventId(
        eventId: widget.eventId,
      );

      if (!mounted) return;

      setState(() {
        _shares = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _isArabic
            ? 'تعذر تحميل المشاركات'
            : 'Failed to load shares';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedImage = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedImage == null) return;

    setState(() {
      _selectedImage = File(pickedImage.path);
    });
  }

  Future<void> _submitShare() async {
    final text = _textController.text.trim();

    if (text.isEmpty && _selectedImage == null) {
      setState(() {
        _errorMessage = _isArabic
            ? 'اكتبي نص أو اختاري صورة أولًا'
            : 'Write something or choose an image first';
      });
      return;
    }

    setState(() {
      _isPosting = true;
      _errorMessage = null;
    });

    try {
      final newShare = await _service.createShare(
        eventId: widget.eventId,
        text: text,
        imageFile: _selectedImage,
      );

      if (!mounted) return;

      setState(() {
        _shares.insert(0, newShare);
        _textController.clear();
        _selectedImage = null;
        _isPosting = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _isArabic
            ? 'تعذر نشر المشاركة'
            : 'Failed to post share';
        _isPosting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.82,
        decoration: const BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),

            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isArabic ? 'شاركنا فعالياتك' : 'Share Your Activities',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadShares,
                color: AppColors.gold,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  children: [
                    _CreateShareCard(
                      textController: _textController,
                      selectedImage: _selectedImage,
                      isPosting: _isPosting,
                      isArabic: _isArabic,
                      onPickImage: _pickImage,
                      onRemoveImage: () {
                        setState(() {
                          _selectedImage = null;
                        });
                      },
                      onSubmit: _submitShare,
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 14,
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    Text(
                      _isArabic ? 'مشاركات الناس' : 'People Shares',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 35),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.gold,
                          ),
                        ),
                      )
                    else if (_shares.isEmpty)
                      _EmptySharesText(isArabic: _isArabic)
                    else
                      ..._shares.map(
                            (share) => _ShareCard(
                          share: share,
                          service: _service,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateShareCard extends StatelessWidget {
  final TextEditingController textController;
  final File? selectedImage;
  final bool isPosting;
  final bool isArabic;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final VoidCallback onSubmit;

  const _CreateShareCard({
    required this.textController,
    required this.selectedImage,
    required this.isPosting,
    required this.isArabic,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: textController,
            minLines: 3,
            maxLines: 5,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: isArabic
                  ? 'اكتبي عن فعاليتك أو مشاركتك...'
                  : 'Write about your activity or participation...',
              hintStyle: const TextStyle(
                color: AppColors.mutedText,
              ),
              filled: true,
              fillColor: AppColors.primary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.gold,
                  width: 1.4,
                ),
              ),
            ),
          ),

          if (selectedImage != null) ...[
            const SizedBox(height: 14),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.file(
                    selectedImage!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: onRemoveImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isPosting ? null : onPickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(isArabic ? 'صورة' : 'Image'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(
                      color: AppColors.gold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isPosting ? null : onSubmit,
                  icon: isPosting
                      ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryDark,
                    ),
                  )
                      : const Icon(Icons.send),
                  label: Text(isArabic ? 'نشر' : 'Post'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  final EventShareModel share;
  final EventShareService service;

  const _ShareCard({
    required this.share,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = service.getFullImageUrl(share.imageUrl);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.gold,
                child: Icon(
                  Icons.person,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  share.userName.isEmpty ? 'User' : share.userName,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                share.createdAt,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          if (share.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              share.text,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],

          if (imageUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 140,
                    width: double.infinity,
                    color: AppColors.primary,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.gold,
                      size: 45,
                    ),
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

class _EmptySharesText extends StatelessWidget {
  final bool isArabic;

  const _EmptySharesText({
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Center(
        child: Text(
          isArabic
              ? 'لا توجد مشاركات بعد، كوني أول من يشارك.'
              : 'No shares yet, be the first to share.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}