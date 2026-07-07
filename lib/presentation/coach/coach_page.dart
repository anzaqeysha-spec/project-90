import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../providers/repository_providers.dart';

/// The AI coach — a disciplined, supportive voice. Fully local and
/// rule-based: no cloud, no account, no data leaves the device.
class CoachPage extends ConsumerStatefulWidget {
  const CoachPage({super.key});

  @override
  ConsumerState<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends ConsumerState<CoachPage> {
  final List<_Msg> _messages = [];
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final coach = ref.read(coachServiceProvider);
      final ctx = ref.read(coachContextProvider);
      setState(() => _messages.add(_Msg.coach(coach.homeLine(ctx))));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _ask(String intent, String label) {
    final coach = ref.read(coachServiceProvider);
    final ctx = ref.read(coachContextProvider);
    HapticFeedback.selectionClick();
    setState(() {
      _messages.add(_Msg.user(label));
      _messages.add(_Msg.coach(coach.reply(intent, ctx)));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final coach = ref.watch(coachServiceProvider);
    final prompts = coach.prompts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              itemCount: _messages.length,
              itemBuilder: (context, i) => _Bubble(msg: _messages[i]),
            ),
          ),
          _PromptBar(
            prompts: prompts,
            onTap: (p) => _ask(p.intent, p.label),
          ),
        ],
      ),
    );
  }
}

class _Msg {
  final String text;
  final bool fromCoach;
  const _Msg(this.text, this.fromCoach);
  factory _Msg.coach(String t) => _Msg(t, true);
  factory _Msg.user(String t) => _Msg(t, false);
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});
  final _Msg msg;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;

    if (!msg.fromCoach) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(top: 8, left: 40),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.brand,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(msg.text,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 12, right: 30),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: AppColors.brandGradient),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Text(msg.text,
                    style: t.textTheme.bodyLarge!
                        .copyWith(fontWeight: FontWeight.w600, height: 1.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptBar extends StatelessWidget {
  const _PromptBar({required this.prompts, required this.onTap});
  final List prompts;
  final void Function(dynamic) onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in prompts)
              ActionChip(
                label: Text(p.label),
                onPressed: () => onTap(p),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
