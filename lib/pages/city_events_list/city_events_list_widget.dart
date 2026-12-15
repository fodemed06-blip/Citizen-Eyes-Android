import '/backend/backend.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Agenda de la ville : barre des mois à venir, calendrier du mois avec les
/// jours d'événements marqués, puis la liste (du mois ou du jour choisi).
class CityEventsListWidget extends StatefulWidget {
  const CityEventsListWidget({super.key});

  static String routeName = 'CityEventsList';
  static String routePath = '/cityEvents';

  @override
  State<CityEventsListWidget> createState() => _CityEventsListWidgetState();
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class _CityEventsListWidgetState extends State<CityEventsListWidget> {
  static const _monthsAhead = 12;

  final _today = _day(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  DateTime? _selectedDay;
  final _monthsScroll = ScrollController();
  Stream<List<CityEventsRecord>>? _stream;

  List<DateTime> get _months => [
        for (var i = 0; i < _monthsAhead; i++)
          DateTime(_today.year, _today.month + i),
      ];

  @override
  void initState() {
    super.initState();
    final key = currentCityKey();
    if (key.isNotEmpty) _stream = queryCityEventsRecord(city: key);
  }

  @override
  void dispose() {
    _monthsScroll.dispose();
    super.dispose();
  }

  // Un événement couvre tous les jours de son début à sa fin.
  bool _onDay(CityEventsRecord e, DateTime day) {
    if (e.startAt == null) return false;
    final start = _day(e.startAt!);
    final end = _day(e.endAt ?? e.startAt!);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  bool _inMonth(CityEventsRecord e, DateTime month) {
    if (e.startAt == null) return false;
    final last = DateTime(month.year, month.month + 1, 0);
    final start = _day(e.startAt!);
    final end = _day(e.endAt ?? e.startAt!);
    return !end.isBefore(month) && !start.isAfter(last);
  }

  void _selectMonth(DateTime m) {
    final i = _months.indexOf(m);
    if (i < 0) return;
    setState(() {
      _month = m;
      _selectedDay = null;
    });
    if (_monthsScroll.hasClients) {
      _monthsScroll.animateTo(
        (i * 96.0 - 16).clamp(0.0, _monthsScroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _shiftMonth(int delta) {
    final i = _months.indexOf(_month) + delta;
    if (i >= 0 && i < _months.length) _selectMonth(_months[i]);
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'home_agenda')),
      body: _stream == null
          ? ListView(children: [
              CityEmptyState(
                  icon: Icons.event_outlined,
                  message: cityEmptyMessage(context, 'home_no_events')),
            ])
          : StreamBuilder<List<CityEventsRecord>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CityLoader();
                return _buildAgenda(context, snapshot.data!);
              },
            ),
    );
  }

  Widget _buildAgenda(BuildContext context, List<CityEventsRecord> events) {
    final monthEvents = events.where((e) => _inMonth(e, _month)).toList();
    final shown = _selectedDay == null
        ? monthEvents
        : monthEvents.where((e) => _onDay(e, _selectedDay!)).toList();

    final listTitle = _selectedDay == null
        ? _cap(fmtDate(context, _month, 'MMMM y'))
        : _cap(fmtDate(context, _selectedDay, 'EEEE d MMMM'));

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _buildMonthBar(context, events),
        _buildCalendar(context, monthEvents),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  listTitle,
                  style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kCityText),
                ),
              ),
              if (_selectedDay != null)
                ActionChip(
                  label: Text(tr(context, 'agenda_all_month')),
                  labelStyle:
                      GoogleFonts.readexPro(fontSize: 12, color: kCityGreen),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: kCityGreen.withOpacity(0.3)),
                  onPressed: () => setState(() => _selectedDay = null),
                )
              else
                Text(
                  tr(context, 'agenda_count')
                      .replaceAll('{n}', '${shown.length}'),
                  style:
                      GoogleFonts.readexPro(fontSize: 13, color: kCityMuted),
                ),
            ],
          ),
        ),
        if (shown.isEmpty)
          CityEmptyState(
            icon: Icons.event_busy_outlined,
            message: tr(context,
                _selectedDay == null ? 'agenda_none_month' : 'agenda_none_day'),
          )
        else
          for (final e in shown) CityEventTile(event: e),
      ],
    );
  }

  /// Barre horizontale des mois à venir, avec le nombre d'événements.
  Widget _buildMonthBar(BuildContext context, List<CityEventsRecord> events) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        controller: _monthsScroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        itemCount: _months.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = _months[i];
          final selected = m == _month;
          final count = events.where((e) => _inMonth(e, m)).length;
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _selectMonth(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 88,
              decoration: BoxDecoration(
                color: selected ? kCityGreen : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _cap(fmtDate(context, m, 'MMM')).replaceAll('.', ''),
                    style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.white : kCityText),
                  ),
                  Text(
                    count == 0
                        ? fmtDate(context, m, 'y')
                        : tr(context, 'agenda_count')
                            .replaceAll('{n}', '$count'),
                    style: GoogleFonts.readexPro(
                        fontSize: 11,
                        color: selected
                            ? Colors.white.withOpacity(0.85)
                            : (count == 0 ? kCityMuted : kCityGreen),
                        fontWeight:
                            count == 0 ? FontWeight.normal : FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Calendrier du mois : jours avec des points s'il y a des événements.
  Widget _buildCalendar(
      BuildContext context, List<CityEventsRecord> monthEvents) {
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = _month.weekday - 1; // lundi en premier
    final rows = ((leading + daysInMonth) / 7).ceil();
    final i = _months.indexOf(_month);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: GestureDetector(
        // Glisser à gauche / à droite pour changer de mois.
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -200) _shiftMonth(1);
          if (v > 200) _shiftMonth(-1);
        },
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  color: kCityGreen,
                  onPressed: i > 0 ? () => _shiftMonth(-1) : null,
                ),
                Expanded(
                  child: Text(
                    _cap(fmtDate(context, _month, 'MMMM y')),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kCityText),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  color: kCityGreen,
                  onPressed:
                      i < _months.length - 1 ? () => _shiftMonth(1) : null,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                // Le 1er janvier 2024 est un lundi.
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Center(
                      child: Text(
                        fmtDate(context, DateTime(2024, 1, 1 + d), 'EEEEE')
                            .toUpperCase(),
                        style: GoogleFonts.readexPro(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: kCityMuted),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (var r = 0; r < rows; r++)
              Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: _buildDayCell(r * 7 + c - leading + 1,
                          daysInMonth, monthEvents),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(
      int dayNum, int daysInMonth, List<CityEventsRecord> monthEvents) {
    if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox(height: 44);
    final day = DateTime(_month.year, _month.month, dayNum);
    final count = monthEvents.where((e) => _onDay(e, day)).length;
    final isToday = day == _today;
    final isPast = day.isBefore(_today);
    final selected = day == _selectedDay;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: count == 0
          ? null
          : () => setState(() => _selectedDay = selected ? null : day),
      child: SizedBox(
        height: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? kCityGreen
                    : (count > 0 ? kCityGreen.withOpacity(0.10) : null),
                border: isToday && !selected
                    ? Border.all(color: kCityGreen, width: 1.5)
                    : null,
              ),
              child: Text(
                '$dayNum',
                style: GoogleFonts.readexPro(
                  fontSize: 14,
                  fontWeight: count > 0 || isToday
                      ? FontWeight.w600
                      : FontWeight.normal,
                  color: selected
                      ? Colors.white
                      : (isPast ? kCityMuted.withOpacity(0.5) : kCityText),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var k = 0; k < count.clamp(0, 3); k++)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: const BoxDecoration(
                        color: kCityGreen, shape: BoxShape.circle),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
