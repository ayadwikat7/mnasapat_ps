import 'package:flutter/material.dart';
import 'package:mnaspat_ps/models/ai_good_deed_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/models/ai_good_deed_model.dart';

class DailyGoodDeedScreen extends StatefulWidget {
  final int? eventId;
  final DateTime? date;
  final String lang;

  const DailyGoodDeedScreen({
    super.key,
    this.eventId,
    this.date,
    required this.lang,
  });

  @override
  State<DailyGoodDeedScreen> createState() => _DailyGoodDeedScreenState();
}

class _DailyGoodDeedScreenState extends State<DailyGoodDeedScreen> {
  final AiGoodDeedService _service = AiGoodDeedService();
  final TextEditingController _impactController = TextEditingController();

  AiGoodDeedModel? _goodDeed;

  bool _isLoading = true;
  bool _isCompleted = false;
  String? _errorMessage;

  int _localCommunityCount = 0;
  int _selectedActionIndex = 0;

  List<_GoodDeedActionOption> _actionOptions = [];
  List<String> _myImpactNotes = [];

  bool get _isArabic => widget.lang == 'ar';

  @override
  void initState() {
    super.initState();
    _loadGoodDeed();
  }

  @override
  void dispose() {
    _impactController.dispose();
    super.dispose();
  }

  Future<void> _loadGoodDeed() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.eventId == null) {
        throw Exception('Event id is required for AI good deed');
      }

      final result = await _service.generateGoodDeedByEventId(
        eventId: widget.eventId!,
        lang: widget.lang,
      );

      await _loadLocalState(result);

      if (!mounted) return;

      setState(() {
        _goodDeed = result;
        _actionOptions = _buildActionOptions(result);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _isArabic
            ? 'تعذر تحميل اقتراح الذكاء الاصطناعي'
            : 'Failed to load AI good deed suggestion';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadLocalState(AiGoodDeedModel deed) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _storageKey(deed);

    final completed = prefs.getBool('${key}_completed') ?? false;
    final count =
        prefs.getInt('${key}_count') ?? _defaultCommunityCount(deed.category);
    final notes = prefs.getStringList('${key}_notes') ?? [];

    _isCompleted = completed;
    _localCommunityCount = count;
    _myImpactNotes = notes;
  }

  Future<void> _markAsCompleted() async {
    final deed = _goodDeed;
    if (deed == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = _storageKey(deed);

    if (_isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'تم تسجيل إنجازك مسبقًا لهذا العمل'
                : 'You already marked this deed as completed',
          ),
          backgroundColor: AppColors.cardDark,
        ),
      );
      return;
    }

    setState(() {
      _isCompleted = true;
      _localCommunityCount++;
    });

    await prefs.setBool('${key}_completed', true);
    await prefs.setInt('${key}_count', _localCommunityCount);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deed.encouragementMessage.isNotEmpty
              ? deed.encouragementMessage
              : (_isArabic
              ? 'يعطيك العافية، عمل صغير بصنع أثر كبير'
              : 'Great job! A small act can make a big impact'),
        ),
        backgroundColor: AppColors.cardDark,
      ),
    );
  }

  Future<void> _saveImpactNote() async {
    final deed = _goodDeed;
    if (deed == null) return;

    final text = _impactController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'اكتبي كيف ساهمتِ اليوم أولًا'
                : 'Write how you contributed first',
          ),
          backgroundColor: AppColors.cardDark,
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final key = _storageKey(deed);

    setState(() {
      _myImpactNotes.insert(0, text);
      _impactController.clear();
    });

    await prefs.setStringList('${key}_notes', _myImpactNotes);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isArabic ? 'تم حفظ أثرك لهذا اليوم' : 'Your impact note has been saved',
        ),
        backgroundColor: AppColors.cardDark,
      ),
    );
  }

  Future<void> _shareSuggestion() async {
    final deed = _goodDeed;
    if (deed == null) return;

    final selectedAction = _actionOptions.isNotEmpty
        ? _actionOptions[_selectedActionIndex].text
        : deed.mainSuggestion;

    final message = _isArabic
        ? '''
${deed.title}

المناسبة: ${deed.relatedEventName.isEmpty ? 'مناسبة اليوم' : deed.relatedEventName}

اقتراح الذكاء الاصطناعي:
${deed.mainSuggestion}

طريقة ممكنة:
$selectedAction

${deed.encouragementMessage}

من تطبيق مناسبات فلسطين
'''
        : '''
${deed.title}

Occasion: ${deed.relatedEventName.isEmpty ? 'Today’s occasion' : deed.relatedEventName}

AI good deed suggestion:
${deed.mainSuggestion}

Possible action:
$selectedAction

${deed.encouragementMessage}

From Palestine Events App
''';

    await Share.share(message);
  }

  String _storageKey(AiGoodDeedModel deed) {
    final eventPart = widget.eventId?.toString() ?? deed.date;
    return 'ai_good_deed_${deed.category}_$eventPart';
  }

  int _defaultCommunityCount(String category) {
    final lower = category.toLowerCase();

    if (lower.contains('ramadan')) return 42;
    if (lower.contains('eid')) return 35;
    if (lower.contains('land')) return 27;
    if (lower.contains('prison')) return 31;
    if (lower.contains('nakba')) return 24;
    if (lower.contains('solidarity')) return 29;

    return 18;
  }

  IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();

    if (lower.contains('ramadan')) return Icons.nights_stay_outlined;
    if (lower.contains('eid')) return Icons.card_giftcard_outlined;
    if (lower.contains('land')) return Icons.park_outlined;
    if (lower.contains('prison')) return Icons.mail_outline;
    if (lower.contains('nakba')) return Icons.history_edu_outlined;
    if (lower.contains('naksa')) return Icons.menu_book_outlined;
    if (lower.contains('solidarity')) return Icons.diversity_3_outlined;
    if (lower.contains('labor')) return Icons.handyman_outlined;
    if (lower.contains('independence')) return Icons.flag_outlined;
    if (lower.contains('qadr')) return Icons.star_border_rounded;
    if (lower.contains('isra')) return Icons.auto_awesome_outlined;
    if (lower.contains('mawlid')) return Icons.favorite_border;

    return Icons.volunteer_activism_outlined;
  }

  List<_GoodDeedActionOption> _buildActionOptions(AiGoodDeedModel deed) {
    return [
      _GoodDeedActionOption(
        title: _isArabic ? 'سريع' : 'Quick',
        text: deed.quickAction.isNotEmpty
            ? deed.quickAction
            : (_isArabic
            ? 'شارك كلمة طيبة أو رسالة دعم مع شخص يحتاجها.'
            : 'Share a kind word or support message with someone who needs it.'),
        icon: Icons.flash_on_outlined,
      ),
      _GoodDeedActionOption(
        title: _isArabic ? 'متوسط' : 'Medium',
        text: deed.mediumAction.isNotEmpty
            ? deed.mediumAction
            : (_isArabic
            ? 'ساعد شخصًا حولك بمهمة بسيطة أو خدمة صغيرة.'
            : 'Help someone around you with a simple task or small service.'),
        icon: Icons.handshake_outlined,
      ),
      _GoodDeedActionOption(
        title: _isArabic ? 'مؤثر' : 'Impact',
        text: deed.impactAction.isNotEmpty
            ? deed.impactAction
            : (_isArabic
            ? 'شارك في مبادرة مجتمعية أو شجّع غيرك على عمل الخير.'
            : 'Join a community initiative or encourage others to do good.'),
        icon: Icons.volunteer_activism_outlined,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.primaryDark,
        body: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppColors.gold,
            ),
            const SizedBox(height: 18),
            Text(
              _isArabic
                  ? 'الذكاء الاصطناعي يجهز اقتراح مناسب...'
                  : 'AI is preparing a suitable suggestion...',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.smart_toy_outlined,
                color: AppColors.gold,
                size: 58,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 17,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _loadGoodDeed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.primaryDark,
                ),
                child: Text(_isArabic ? 'إعادة المحاولة' : 'Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final goodDeed = _goodDeed;

    if (goodDeed == null) {
      return const SizedBox();
    }

    final selectedAction = _actionOptions.isNotEmpty
        ? _actionOptions[_selectedActionIndex]
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            title: _isArabic ? 'عمل الخير بالذكاء الاصطناعي' : 'AI Good Deed',
          ),

          const SizedBox(height: 22),

          _MainGoodDeedCard(
            title: goodDeed.title,
            suggestion: goodDeed.mainSuggestion,
            relatedEventName: goodDeed.relatedEventName,
            icon: _iconForCategory(goodDeed.category),
          ),

          const SizedBox(height: 16),

          _AiBadgeCard(
            isArabic: _isArabic,
          ),

          const SizedBox(height: 16),

          _CommunityImpactCard(
            isArabic: _isArabic,
            count: _localCommunityCount,
            isCompleted: _isCompleted,
          ),

          const SizedBox(height: 16),

          _ActionOptionsCard(
            isArabic: _isArabic,
            options: _actionOptions,
            selectedIndex: _selectedActionIndex,
            onSelected: (index) {
              setState(() {
                _selectedActionIndex = index;
              });
            },
          ),

          if (selectedAction != null) ...[
            const SizedBox(height: 14),
            _SelectedActionCard(
              title: selectedAction.title,
              text: selectedAction.text,
              icon: selectedAction.icon,
            ),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _markAsCompleted,
                  icon: Icon(
                    _isCompleted
                        ? Icons.check_circle_outline
                        : Icons.favorite_border,
                    size: 20,
                  ),
                  label: Text(
                    _isCompleted
                        ? (_isArabic ? 'تم الإنجاز' : 'Completed')
                        : (_isArabic ? 'أنجزت عمل الخير' : 'I did it'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _shareSuggestion,
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 20,
                  ),
                  label: Text(
                    _isArabic ? 'شارك الاقتراح' : 'Share',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: const BorderSide(
                      color: AppColors.gold,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _InfoCard(
            icon: Icons.category_outlined,
            title: _isArabic ? 'نوع الاقتراح' : 'Suggestion Type',
            value: goodDeed.category,
          ),

          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.calendar_today_outlined,
            title: _isArabic ? 'التاريخ' : 'Date',
            value: goodDeed.date,
          ),

          if (goodDeed.encouragementMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.favorite_border,
              title: _isArabic ? 'رسالة تشجيعية' : 'Encouragement',
              value: goodDeed.encouragementMessage,
            ),
          ],

          const SizedBox(height: 18),

          _ImpactNoteCard(
            isArabic: _isArabic,
            controller: _impactController,
            notes: _myImpactNotes,
            onSave: _saveImpactNote,
          ),

          const SizedBox(height: 18),

          _IdeaCard(
            isArabic: _isArabic,
          ),
        ],
      ),
    );
  }
}

class _GoodDeedActionOption {
  final String title;
  final String text;
  final IconData icon;

  const _GoodDeedActionOption({
    required this.title,
    required this.text,
    required this.icon,
  });
}

class _Header extends StatelessWidget {
  final String title;

  const _Header({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.gold,
            size: 30,
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _MainGoodDeedCard extends StatelessWidget {
  final String title;
  final String suggestion;
  final String relatedEventName;
  final IconData icon;

  const _MainGoodDeedCard({
    required this.title,
    required this.suggestion,
    required this.relatedEventName,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.border,
          width: 1.3,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.gold,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: AppColors.gold,
              size: 44,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),

          if (relatedEventName.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_available,
                    color: AppColors.gold,
                    size: 18,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      relatedEventName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),

          Text(
            suggestion,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 17,
              height: 1.7,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiBadgeCard extends StatelessWidget {
  final bool isArabic;

  const _AiBadgeCard({
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.smart_toy_outlined,
            color: AppColors.gold,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isArabic
                  ? 'تم توليد هذا الاقتراح باستخدام الذكاء الاصطناعي حسب المناسبة المختارة.'
                  : 'This suggestion was generated by AI based on the selected occasion.',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityImpactCard extends StatelessWidget {
  final bool isArabic;
  final int count;
  final bool isCompleted;

  const _CommunityImpactCard({
    required this.isArabic,
    required this.count,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.groups_2_outlined,
            color: AppColors.gold,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isCompleted
                  ? (isArabic
                  ? 'أنتِ ضمن $count شخص نشروا الخير لهذه المناسبة'
                  : 'You are among $count people who spread good for this occasion')
                  : (isArabic
                  ? '$count شخص شاركوا بعمل خير لهذه المناسبة'
                  : '$count people joined a good deed for this occasion'),
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionOptionsCard extends StatelessWidget {
  final bool isArabic;
  final List<_GoodDeedActionOption> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _ActionOptionsCard({
    required this.isArabic,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'اختاري طريقة تناسبك' : 'Choose what fits you',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: List.generate(options.length, (index) {
              final option = options[index];
              final isSelected = selectedIndex == index;

              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: index == options.length - 1 ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () => onSelected(index),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.gold : AppColors.primary,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColors.gold,
                          width: 1.1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            option.icon,
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.gold,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            option.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SelectedActionCard extends StatelessWidget {
  final String title;
  final String text;
  final IconData icon;

  const _SelectedActionCard({
    required this.title,
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.gold,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactNoteCard extends StatelessWidget {
  final bool isArabic;
  final TextEditingController controller;
  final List<String> notes;
  final VoidCallback onSave;

  const _ImpactNoteCard({
    required this.isArabic,
    required this.controller,
    required this.notes,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'اكتبي كيف ساهمتِ' : 'Write your impact',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: controller,
            minLines: 3,
            maxLines: 5,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: isArabic
                  ? 'مثال: زرعت نبتة صغيرة أو شاركت معلومة...'
                  : 'Example: I planted a small plant or shared a useful fact...',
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
                  width: 1.3,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                isArabic ? 'احفظ أثري' : 'Save my impact',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.gold,
                side: const BorderSide(
                  color: AppColors.gold,
                  width: 1.1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          if (notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...notes.take(3).map(
                  (note) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Text(
                  note,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) {
      return const SizedBox();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.gold,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  final bool isArabic;

  const _IdeaCard({
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: AppColors.gold,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isArabic
                  ? 'الاقتراحات هنا يتم توليدها حسب المناسبة المختارة حتى تكون أكثر تفاعلًا وقربًا من المجتمع.'
                  : 'Suggestions here are generated based on the selected occasion to make them more interactive and community-focused.',
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}