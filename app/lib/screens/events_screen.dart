import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final list = state.filteredEvents();
    return RefreshList(
      onRefresh: state.loadEvents,
      children: [
        const PageHeader(),
        _SearchBox(
          controller: _search,
          hint: 'Арга хэмжээ хайх...',
          onChanged: state.setEventSearch,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final filter in eventFilters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => state.setEventFilter(filter.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: state.eventFilter == filter.$1
                            ? MraColors.navy
                            : Colors.white,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: state.eventFilter == filter.$1
                              ? MraColors.navy
                              : const Color(0xFFE5EAF1),
                        ),
                      ),
                      child: Text(
                        filter.$2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: state.eventFilter == filter.$1
                              ? Colors.white
                              : const Color(0xFF67778B),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SectionTitle(title: 'Арга хэмжээ (${list.length})'),
        LoadGate(
          load: state.loadState('events'),
          isEmpty: list.isEmpty,
          empty: EmptyState(
            emoji: '🔎',
            text: state.events.isEmpty
                ? 'Одоогоор арга хэмжээ нийтлэгдээгүй байна.'
                : 'Тохирох арга хэмжээ олдсонгүй.',
          ),
          onRetry: state.loadEvents,
          children: [
            for (final e in list)
              EventCard(event: e, onTap: () => state.showEvent(e.id)),
          ],
        ),
      ],
    );
  }
}

class SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  const SearchBox({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _SearchBox(controller: controller, hint: hint, onChanged: onChanged);
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  const _SearchBox({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: Color(0xFF8E9AAB)),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8E9AAB),
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(fontSize: 12, color: Color(0xFF26374D)),
            ),
          ),
        ],
      ),
    );
  }
}
