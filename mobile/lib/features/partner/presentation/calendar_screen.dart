import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error_text.dart';
import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../data/partner_repository.dart';
import '../domain/partner_models.dart';

/// Onglet « Calendrier » : choisir une chambre, puis toucher un ou deux jours pour ouvrir, fermer ou changer le prix.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  int? _place;
  int? _room;
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _from;
  DateTime? _to;
  final _price = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _clear() {
    _from = null;
    _to = null;
    _price.clear();
  }

  void _pick(DateTime day) => setState(() {
        if (_from == null || _to != null || day.isBefore(_from!)) {
          _from = day;
          _to = null;
        } else {
          _to = day;
        }
      });

  Future<void> _apply(CalendarQuery query, {required bool open}) async {
    final l10n = AppLocalizations.of(context);
    final price = double.tryParse(_price.text.replaceAll(RegExp(r'\s'), ''));
    setState(() => _busy = true);
    try {
      await ref.read(partnerRepositoryProvider).setDays(query.accommodation, query.room, _from!, _to ?? _from!, open: open, price: open ? price : null);
      ref.invalidate(calendarProvider(query));
      if (mounted) {
        setState(_clear);
        showMessage(context, l10n.calendarSaved);
      }
    } catch (e) {
      if (mounted) showMessage(context, errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 32), children: [
        Text(l10n.navCalendar, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        ...asyncChildren<List<Establishment>>(context, ref.watch(establishmentsProvider), onRetry: () => ref.invalidate(establishmentsProvider), builder: (places) {
          if (places.isEmpty) return [EmptyState(icon: Icons.add_business_outlined, message: l10n.partnerNoPlace)];
          final place = places.where((p) => p.id == _place).firstOrNull ?? places.first;

          return [
            DropdownButtonFormField<int>(
              key: ValueKey('place-${place.id}'),
              initialValue: place.id,
              isExpanded: true,
              items: [for (final p in places) DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() {
                _place = v;
                _room = null;
                _clear();
              }),
            ),
            const SizedBox(height: 10),
            ...asyncChildren<List<PartnerRoom>>(context, ref.watch(partnerRoomsProvider(place.id)), onRetry: () => ref.invalidate(partnerRoomsProvider(place.id)), builder: (rooms) {
              if (rooms.isEmpty) return [EmptyState(icon: Icons.bed_outlined, message: l10n.partnerNoRoom)];
              final room = rooms.where((r) => r.id == _room).firstOrNull ?? rooms.first;
              final query = (accommodation: place.id, room: room.id, month: _month);

              return [
                DropdownButtonFormField<int>(
                  key: ValueKey('room-${room.id}'),
                  initialValue: room.id,
                  isExpanded: true,
                  items: [for (final r in rooms) DropdownMenuItem(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis))],
                  onChanged: (v) => setState(() {
                    _room = v;
                    _clear();
                  }),
                ),
                const SizedBox(height: 12),
                _monthHeader(context),
                ...asyncChildren<List<CalendarDay>>(context, ref.watch(calendarProvider(query)), onRetry: () => ref.invalidate(calendarProvider(query)), builder: (days) => [
                      _Grid(days: days, from: _from, to: _to, onPick: _pick),
                      const SizedBox(height: 14),
                      if (_from == null)
                        Text(l10n.calendarHelp, style: theme.textTheme.bodySmall)
                      else
                        _actions(context, query),
                    ]),
              ];
            }),
          ];
        }),
      ]),
    );
  }

  Widget _monthHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final first = DateTime(DateTime.now().year, DateTime.now().month);

    return Row(children: [
      IconButton(key: const Key('month-previous'), tooltip: l10n.calendarPrevious, onPressed: _month.isAfter(first) ? () => setState(() { _month = DateTime(_month.year, _month.month - 1); _clear(); }) : null, icon: const Icon(Icons.chevron_left_rounded)),
      Expanded(child: Center(child: Text(DateFormat('MMMM y', lang).format(_month), style: Theme.of(context).textTheme.titleMedium))),
      IconButton(key: const Key('month-next'), tooltip: l10n.calendarNext, onPressed: () => setState(() { _month = DateTime(_month.year, _month.month + 1); _clear(); }), icon: const Icon(Icons.chevron_right_rounded)),
    ]);
  }

  Widget _actions(BuildContext context, CalendarQuery query) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    String day(DateTime d) => DateFormat('d MMM', lang).format(d);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(_to == null || _to == _from ? day(_from!) : '${day(_from!)} → ${day(_to!)}', key: const Key('calendar-selection'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          TextField(key: const Key('calendar-price'), controller: _price, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: l10n.calendarPrice)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(key: const Key('calendar-close'), onPressed: _busy ? null : () => _apply(query, open: false), child: Text(l10n.calendarClose))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton(key: const Key('calendar-open'), onPressed: _busy ? null : () => _apply(query, open: true), child: Text(l10n.calendarOpen))),
          ]),
        ]),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.days, required this.from, required this.to, required this.onPick});

  final List<CalendarDay> days;
  final DateTime? from;
  final DateTime? to;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final offset = days.first.date.weekday - 1; // semaine commençant le lundi
    final initials = [for (var i = 0; i < 7; i++) DateFormat('E', lang).format(DateTime(2024, 1, 1 + i)).substring(0, 1).toUpperCase()];

    return Column(children: [
      Row(children: [for (final d in initials) Expanded(child: Center(child: Text(d, style: Theme.of(context).textTheme.bodySmall)))]),
      const SizedBox(height: 4),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 0.82,
        children: [
          for (var i = 0; i < offset; i++) const SizedBox.shrink(),
          for (final d in days) _cell(d, today, lang),
        ],
      ),
    ]);
  }

  Widget _cell(CalendarDay d, DateTime today, String lang) {
    final past = d.date.isBefore(today);
    final selected = from != null && !d.date.isBefore(from!) && !d.date.isAfter(to ?? from!);
    final background = selected ? Brand.black : (d.open ? const Color(0xFFF0FDF4) : const Color(0xFFFFE4E4));
    final color = selected ? Colors.white : (past ? Brand.textMuted : Brand.black);

    return Semantics(
      label: '${d.date.day} ${d.open ? '' : '✕'}',
      child: InkWell(
        key: Key('day-${d.date.day}'),
        borderRadius: BorderRadius.circular(10),
        onTap: past ? null : () => onPick(d.date),
        child: Container(
          decoration: BoxDecoration(color: past ? Brand.surfaceMuted : background, borderRadius: BorderRadius.circular(10)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${d.date.day}', style: TextStyle(fontFamily: Brand.fontText, fontWeight: FontWeight.w700, color: color, decoration: d.open || past ? null : TextDecoration.lineThrough)),
            if (!past) FittedBox(child: Text(formatFcfa(d.price, lang), style: TextStyle(fontFamily: Brand.fontText, fontSize: 9.5, color: selected ? Colors.white70 : Brand.textMuted))),
          ]),
        ),
      ),
    );
  }
}
