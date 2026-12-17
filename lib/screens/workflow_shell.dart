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
            final hero = _WorkflowHero(
              eyebrow: eyebrow,
              title: title,
              subtitle: subtitle,
              icon: icon,
              facts: facts,
              compact: !wide || compactHeight,
            );
            final formCard = Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 640 : 560),
                child: Container(
                  padding: EdgeInsets.all(wide ? 22 : 16),
                  decoration: BoxDecoration(
                    color: ResqColors.card,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFE2D6C5)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 28,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: child,
                  ),
                ),
              ),
            );

            final verticalPadding = wide ? 24.0 : 12.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 24 : 14,
                vertical: verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (verticalPadding * 2),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child:
                          wide
                              ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 4, child: hero),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 7, child: formCard),
                                ],
                              )
                              : Column(
                                children: [
                                  hero,
                                  const SizedBox(height: 14),
                                  formCard,
                                ],
                              ),
                    ),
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

class _WorkflowHero extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> facts;
  final bool compact;

  const _WorkflowHero({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.facts,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        color: ResqColors.asphalt,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 42 : 50,
                height: compact ? 42 : 50,
                decoration: BoxDecoration(
                  color: ResqColors.rescue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: compact ? 24 : 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  eyebrow.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFB9C2D4),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 16 : 28),
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 26 : 34,
              height: 1.03,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 13),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFFC5CCDA),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
          if (facts.isNotEmpty) ...[
            SizedBox(height: compact ? 14 : 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ResqColors.asphaltSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF40516E)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
