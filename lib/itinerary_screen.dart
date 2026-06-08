import 'package:flutter/material.dart';
import 'api_service.dart';

class ItineraryScreen extends StatelessWidget {
  final String itinerary;
  final int days;
  final String budget;
  final List<String> interests;
  final String travelWith;
  final String startingLocation;
  final List<WeatherDay> weatherData;

  const ItineraryScreen({
    super.key,
    required this.itinerary,
    required this.days,
    required this.budget,
    required this.interests,
    required this.travelWith,
    required this.startingLocation,
    required this.weatherData,
  });

  static const _primary = Color(0xFF1A3C34);

  List<Map<String, String>> _parseDays(String text) {
    List<Map<String, String>> result = [];
    final regex = RegExp(
      r'\*{0,2}DAY\s+(\d+)\s*:\s*\*{0,2}',
      caseSensitive: false,
    );
    final matches = regex.allMatches(text).toList();

    if (matches.isEmpty) {
      result.add({'title': 'Day 1: Your Sri Lanka Adventure', 'content': text});
      return result;
    }

    for (int i = 0; i < matches.length; i++) {
      final match = matches[i];
      final start = match.end;
      final end = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final block = text.substring(start, end).trim();
      final lines = block.split('\n');
      final title = lines.first.trim();
      final content = lines.skip(1).join('\n').trim();
      result.add({
        'title': 'Day ${i + 1}: $title',
        'content': content.isNotEmpty ? content : block,
      });
    }
    return result;
  }

  IconData _getWeatherIcon(String icon) {
    switch (icon) {
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'rain':
        return Icons.grain_rounded;
      case 'storm':
        return Icons.thunderstorm_rounded;
      case 'cloudy':
        return Icons.cloud_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  Color _getWeatherColor(String icon) {
    switch (icon) {
      case 'sunny':
        return const Color(0xFFF59E0B);
      case 'rain':
        return const Color(0xFF3B82F6);
      case 'storm':
        return const Color(0xFF8B5CF6);
      case 'cloudy':
        return const Color(0xFF9CA3AF);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  Color _getCrowdColor(int level) {
    if (level >= 80) return const Color(0xFFD85A30);
    if (level >= 50) return const Color(0xFFEF9F27);
    return const Color(0xFF1D9E75);
  }

  Color _getCrowdBgColor(String crowd) {
    if (crowd == 'Very busy') return const Color(0xFFFAECE7);
    if (crowd == 'Busy') return const Color(0xFFFAEEDA);
    return const Color(0xFFE1F5EE);
  }

  Color _getCrowdTextColor(String crowd) {
    if (crowd == 'Very busy') return const Color(0xFF712B13);
    if (crowd == 'Busy') return const Color(0xFF633806);
    return const Color(0xFF085041);
  }

  @override
  Widget build(BuildContext context) {
    final daysList = _parseDays(itinerary);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: _primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _primary,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: Colors.white,
                                size: 11,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'AI Generated',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your $days-Day Sri Lanka\nAdventure',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.place_rounded,
                              color: Colors.white70,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Starting from $startingLocation',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          children: [
                            _chip(Icons.calendar_today_rounded, '$days days'),
                            _chip(Icons.account_balance_wallet_rounded, budget),
                            _chip(Icons.people_rounded, travelWith),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Weather strip ──
          if (weatherData.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_rounded,
                          size: 14,
                          color: _primary,
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Weather forecast',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _primary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Open-Meteo live data',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 110,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: weatherData.length,
                        itemBuilder: (context, index) {
                          final w = weatherData[index];
                          final isFirst = index == 0;
                          return Container(
                            width: 90,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isFirst
                                  ? const Color(0xFFF0F7F4)
                                  : const Color(0xFFF7F8FA),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFirst
                                    ? _primary.withOpacity(0.3)
                                    : const Color(0xFFE8EAF0),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  isFirst ? 'Today' : w.dayName,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[500],
                                    fontWeight: isFirst
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Icon(
                                  _getWeatherIcon(w.icon),
                                  color: _getWeatherColor(w.icon),
                                  size: 22,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${w.temp}°C',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getCrowdBgColor(w.crowd),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    w.crowd,
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: _getCrowdTextColor(w.crowd),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

          // ── Crowd prediction bars ──
          if (weatherData.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1, color: Color(0xFFF0F0F5)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_rounded,
                          size: 14,
                          color: _primary,
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Crowd predictions',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...weatherData.map(
                      (w) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              child: Text(
                                'Day ${w.day}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: w.crowdLevel / 100,
                                  backgroundColor: const Color(0xFFF0F0F5),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _getCrowdColor(w.crowdLevel),
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getCrowdBgColor(w.crowd),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                w.crowd,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                  color: _getCrowdTextColor(w.crowd),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Interests row ──
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1, color: Color(0xFFF0F0F5)),
                  const SizedBox(height: 14),
                  const Text(
                    'Your interests',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF888899),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: interests
                          .map(
                            (i) => Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F7F4),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                i,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Gap ──
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // ── Day cards ──
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _DayCard(
                  dayNumber: index + 1,
                  title: daysList[index]['title'] ?? '',
                  content: daysList[index]['content'] ?? '',
                  isFirst: index == 0,
                  weatherDay: index < weatherData.length
                      ? weatherData[index]
                      : null,
                ),
                childCount: daysList.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ── Bottom buttons ──
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFF0F0F5))),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: _primary,
                ),
                label: const Text(
                  'New trip',
                  style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: const BorderSide(color: Color(0xFFE8EAF0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.bookmark_outline_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text(
                  'Save itinerary',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 11),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ── Day Card ──
class _DayCard extends StatefulWidget {
  final int dayNumber;
  final String title;
  final String content;
  final bool isFirst;
  final WeatherDay? weatherDay;

  const _DayCard({
    required this.dayNumber,
    required this.title,
    required this.content,
    required this.isFirst,
    this.weatherDay,
  });

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> {
  late bool _expanded;
  static const _primary = Color(0xFF1A3C34);

  @override
  void initState() {
    super.initState();
    _expanded = widget.isFirst;
  }

  IconData _getWeatherIcon(String icon) {
    switch (icon) {
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'rain':
        return Icons.grain_rounded;
      case 'storm':
        return Icons.thunderstorm_rounded;
      case 'cloudy':
        return Icons.cloud_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  Color _getWeatherColor(String icon) {
    switch (icon) {
      case 'sunny':
        return const Color(0xFFF59E0B);
      case 'rain':
        return const Color(0xFF3B82F6);
      case 'storm':
        return const Color(0xFF8B5CF6);
      case 'cloudy':
        return const Color(0xFF9CA3AF);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF5)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _expanded ? _primary : Colors.white,
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(15))
                    : BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _expanded
                          ? Colors.white.withOpacity(0.15)
                          : const Color(0xFFF0F7F4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.dayNumber}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: _expanded ? Colors.white : _primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: _expanded
                            ? Colors.white
                            : const Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  if (widget.weatherDay != null) ...[
                    Icon(
                      _getWeatherIcon(widget.weatherDay!.icon),
                      color: _expanded
                          ? Colors.white70
                          : _getWeatherColor(widget.weatherDay!.icon),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.weatherDay!.temp}°',
                      style: TextStyle(
                        fontSize: 12,
                        color: _expanded ? Colors.white70 : Colors.grey[500],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: _expanded ? Colors.white : Colors.grey[400],
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: _parseContent(widget.content)),
            ),
        ],
      ),
    );
  }

  List<Widget> _parseContent(String content) {
    final lines = content
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    return lines.map((line) {
      final t = line.trim();

      if (t.toLowerCase().startsWith('morning:')) {
        return _activityRow(
          Icons.wb_sunny_outlined,
          const Color(0xFFF59E0B),
          const Color(0xFFFFFBEB),
          'Morning',
          t.substring(8).trim(),
        );
      }
      if (t.toLowerCase().startsWith('afternoon:')) {
        return _activityRow(
          Icons.wb_cloudy_outlined,
          const Color(0xFF3B82F6),
          const Color(0xFFEFF6FF),
          'Afternoon',
          t.substring(10).trim(),
        );
      }
      if (t.toLowerCase().startsWith('evening:')) {
        return _activityRow(
          Icons.nights_stay_outlined,
          const Color(0xFF8B5CF6),
          const Color(0xFFF5F3FF),
          'Evening',
          t.substring(8).trim(),
        );
      }
      if (t.toLowerCase().startsWith('local tip:')) {
        return _tipRow(t.substring(10).trim());
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF555566),
            height: 1.5,
          ),
        ),
      );
    }).toList();
  }

  Widget _activityRow(
    IconData icon,
    Color color,
    Color bgColor,
    String label,
    String text,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF444455),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipRow(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 2),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0EBE0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: _primary,
            size: 15,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Local tip',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2D5E4E),
                    height: 1.45,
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
