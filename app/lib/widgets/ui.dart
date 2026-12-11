import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class GlowCircles extends StatelessWidget {
  const GlowCircles({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -68,
      top: -57,
      child: IgnorePointer(
        child: Container(
          width: 215,
          height: 215,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.19)),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.04),
                spreadRadius: 26,
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.04),
                spreadRadius: 55,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final String badge;
  const StatusPill({super.key, required this.label, required this.badge});

  @override
  Widget build(BuildContext context) {
    final style = PillStyle.forBadge(badge);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: style.color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class DemoRibbon extends StatelessWidget {
  final String text;
  const DemoRibbon({super.key, this.text = 'ЗӨВХӨН ТУРШИЛТ'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFC6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF8A641D),
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/logo.png',
                width: 210,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _RoundIcon(
            icon: Icons.notifications_none_rounded,
            onTap: () => state.showTab('news'),
            badge: state.notices.isNotEmpty,
          ),
          const SizedBox(width: 7),
          _RoundIcon(
            icon: Icons.person_outline_rounded,
            onTap: () => state.showTab('profile'),
          ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;
  const _RoundIcon({
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFE9EDF3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: 37,
          height: 37,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(child: Icon(icon, size: 19, color: MraColors.ink)),
              if (badge)
                Positioned(
                  top: 4,
                  right: 5,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: MraColors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 21, bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(
                    action!,
                    style: const TextStyle(
                      color: Color(0xFF244A75),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: Color(0xFF244A75),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String emoji;
  final String text;
  final Widget? child;
  const EmptyState({
    super.key,
    required this.emoji,
    required this.text,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 33),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8492A2),
              fontSize: 12,
              height: 1.6,
            ),
          ),
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}

class ContentCard extends StatelessWidget {
  final Widget child;
  const ContentCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: MraColors.line),
      ),
      child: child,
    );
  }
}

class EventArt extends StatelessWidget {
  final MraEvent event;
  final double width;
  final double height;
  const EventArt({
    super.key,
    required this.event,
    this.width = 94,
    this.height = 90,
  });

  @override
  Widget build(BuildContext context) {
    final asset = eventArtAsset(event);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: eventArtGradient(event.theme),
      ),
      clipBehavior: Clip.antiAlias,
      child: asset == null
          ? Center(
              child: Text(event.emoji, style: const TextStyle(fontSize: 36)),
            )
          : Padding(
              padding: const EdgeInsets.all(4),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
    );
  }
}

class EventCard extends StatelessWidget {
  final MraEvent event;
  final VoidCallback onTap;
  const EventCard({super.key, required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Material(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: Color(0xFFEDF0F4)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                EventArt(event: event),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${catName(event.category)}${event.demo ? ' · ДЕМО' : ''}',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: Color(0xFF527092),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Color(0xFF8491A2),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              event.date,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF8491A2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      StatusPill(
                        label: statusName(event.status),
                        badge: badgeClass(event.status),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF9FAAB8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NoticePreview extends StatelessWidget {
  final Notice notice;
  const NoticePreview({super.key, required this.notice});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MraColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3FF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.notifications_none,
              size: 17,
              color: Color(0xFF4465A8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Text(
                            notice.title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          if (notice.demo) const DemoRibbon(text: 'ДЕМО'),
                        ],
                      ),
                    ),
                    Text(
                      notice.date,
                      style: const TextStyle(
                        color: Color(0xFFA0AAB7),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  notice.body,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: Color(0xFF7A899A),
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

class HeroCard extends StatelessWidget {
  final MraEvent event;
  final VoidCallback onTap;
  const HeroCard({super.key, required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final asset = eventArtAsset(event);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: themeGradient(event.theme),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF081E3D).withValues(alpha: 0.17),
                blurRadius: 33,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 205),
              child: Stack(
                children: [
                  const GlowCircles(),
                  if (asset != null)
                    Positioned(
                      right: -12,
                      bottom: -12,
                      width: 180,
                      height: 180,
                      child: IgnorePointer(
                        child: Image.asset(asset, fit: BoxFit.contain),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.36),
                            ),
                          ),
                          child: Text(
                            '${event.demo ? '✦ ДЕМО · ' : ''}${catName(event.category)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 225,
                          child: Text(
                            event.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              letterSpacing: -0.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        SizedBox(
                          width: 210,
                          child: Text(
                            event.subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: MraColors.gold,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Дэлгэрэнгүй үзэх',
                                style: TextStyle(
                                  color: Color(0xFF152440),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right,
                                size: 15,
                                color: Color(0xFF152440),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final List<Widget> children;
  const MenuCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: MraColors.line),
      ),
      child: Column(children: children),
    );
  }
}

class MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEFF1F5))),
        ),
        child: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF3FC),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF43638F)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF97A1AE),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 17, color: Color(0xFF9FAAB8)),
          ],
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE2E7EF)),
          foregroundColor: const Color(0xFF263F5E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFEEF3FB),
          foregroundColor: const Color(0xFF305888),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFFEEEF),
          foregroundColor: const Color(0xFFC14756),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFF41516A),
        ),
      ),
    );
  }
}

/// Доош татаж шинэчилдэг жагсаалт (хоосон ч гүйлгэж болно)
class RefreshList extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final EdgeInsetsGeometry padding;
  final List<Widget> children;
  const RefreshList({
    super.key,
    required this.onRefresh,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(19, 19, 19, 26),
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: MraColors.gold,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: children,
      ),
    );
  }
}

class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: MraColors.gold,
          ),
        ),
      ),
    );
  }
}

class ErrorBlock extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// true бол хуучин өгөгдлийн дээр харагдах жижиг мөр
  final bool compact;
  const ErrorBlock({
    super.key,
    required this.message,
    required this.onRetry,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 8 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF6D0D4)),
      ),
      child: compact
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Color(0xFFB94F59),
                      fontSize: 11,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Дахин', style: TextStyle(fontSize: 11)),
                ),
              ],
            )
          : Column(
              children: [
                const Text('⚠️', style: TextStyle(fontSize: 30)),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFB94F59),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                SoftButton(
                  label: 'Дахин оролдох',
                  icon: Icons.refresh,
                  onPressed: onRetry,
                ),
              ],
            ),
    );
  }
}

/// Ачаалж байна → алдаа → хоосон → өгөгдөл.
/// Өгөгдөл байгаа үед алдаа гарвал өгөгдлийн дээр жижиг мөрөөр харуулна.
class LoadGate extends StatelessWidget {
  final LoadState load;
  final bool isEmpty;
  final Widget empty;
  final VoidCallback onRetry;
  final List<Widget> children;
  const LoadGate({
    super.key,
    required this.load,
    required this.isEmpty,
    required this.empty,
    required this.onRetry,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (isEmpty) {
      if (load.error != null) {
        return ErrorBlock(message: load.error!, onRetry: onRetry);
      }
      if (load.loading || !load.loaded) return const LoadingBlock();
      return empty;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (load.error != null)
          ErrorBlock(message: load.error!, onRetry: onRetry, compact: true),
        ...children,
      ],
    );
  }
}
