import 'package:flutter/material.dart';
import '../theme.dart';

class ResqWorkflowShell extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> facts;
  final Widget child;

  const ResqWorkflowShell({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
    this.facts = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ResqColors.paper, Color(0xFFF0E4D3)],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final compactHeight = constraints.maxHeight < 620;
            final horizontalPadding = wide ? 28.0 : 14.0;
            final verticalPadding = compactHeight ? 10.0 : wide ? 20.0 : 12.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 780 : 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WorkflowHeader(
                        eyebrow: eyebrow,
                        title: title,
                        subtitle: subtitle,
                        icon: icon,
                        facts: facts,
                        compact: !wide || compactHeight,
                      ),
                      SizedBox(height: compactHeight ? 10 : 14),
                      Container(
                        padding: EdgeInsets.all(wide ? 22 : 16),
                        decoration: BoxDecoration(
                          color: ResqColors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFE2D6C5)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18000000),
                              blurRadius: 22,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WorkflowHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> facts;
  final bool compact;

  const _WorkflowHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.facts,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 40.0 : 46.0;
    final titleStyle = TextStyle(
      color: ResqColors.ink,
      fontSize: compact ? 20 : 25,
      height: 1.12,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.45,
    );

    return Container(
      padding: EdgeInsets.all(compact ? 13 : 17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2D6C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  color: ResqColors.asphalt,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: ResqColors.amber, size: compact ? 22 : 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ResqColors.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(title, style: titleStyle),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: ResqColors.muted,
                        fontSize: compact ? 12.5 : 13.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (facts.isNotEmpty) ...[
            SizedBox(height: compact ? 10 : 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: facts.map((fact) => _FactChip(label: fact)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  final String label;

  const _FactChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6E9D5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE1CDA8)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: ResqColors.asphalt,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ResqFormSection extends StatelessWidget {
  final String title;
  final String? description;
  final Widget child;

  const ResqFormSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ResqColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 3),
          Text(
            description!,
            style: const TextStyle(
              color: ResqColors.muted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class ResqSafetyNotice extends StatelessWidget {
  final String message;

  const ResqSafetyNotice({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8CD91)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.priority_high_rounded, color: Color(0xFF8A5A00), size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF6F4D12),
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResqReviewSummary extends StatelessWidget {
  final Listenable listenable;
  final List<MapEntry<String, String>> Function() entriesBuilder;

  const ResqReviewSummary({
    super.key,
    required this.listenable,
    required this.entriesBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final entries = entriesBuilder()
            .where((entry) => entry.value.trim().isNotEmpty)
            .toList();
        if (entries.isEmpty) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F1E5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2D6C5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(Icons.fact_check_outlined, color: ResqColors.asphalt, size: 17),
                  SizedBox(width: 7),
                  Text(
                    'Review before sending',
                    style: TextStyle(
                      color: ResqColors.asphalt,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ...entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 86,
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            color: ResqColors.muted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            color: ResqColors.ink,
                            fontSize: 12,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
