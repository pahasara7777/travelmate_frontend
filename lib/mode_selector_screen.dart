import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'quiz_screen.dart';
import 'place_picker_screen.dart';
import 'api_service.dart';
import 'itinerary_screen.dart';

class ModeSelectorScreen extends StatelessWidget {
  const ModeSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.bg,
      appBar: AppBar(
        backgroundColor: theme.card,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded,
              size: 20, color: theme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'How do you want to plan?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: theme.border),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Choose your planning style',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Both options use AI to build your final itinerary.',
              style: TextStyle(
                fontSize: 13,
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: 28),

            // AI Mode card
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const QuizScreen()),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ThemeProvider.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI decides for me',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Recommended',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Answer 5 quick questions about your preferences and our AI builds you the perfect personalised itinerary — including weather and crowd predictions.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Start quiz',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ThemeProvider.primaryLight,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded,
                              size: 16,
                              color: ThemeProvider.primaryLight),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Custom mode card
            GestureDetector(
              onTap: () => _openCustomMode(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: theme.iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.map_rounded,
                            color: ThemeProvider.primaryLight,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'I pick my own places',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Choose the specific places you want to visit across Sri Lanka. The AI then organises them into a smart day-by-day plan with a full budget estimate.',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: ThemeProvider.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pick places',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded,
                              size: 16, color: Colors.white),
                        ],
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

  void _openCustomMode(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuickQuizSheet(onSubmit: (days, budget,
          travelWith, startingLocation, places) async {
        Navigator.pop(context);

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(
                    color: ThemeProvider.primaryLight,
                    strokeWidth: 2.5,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Building your custom plan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Organising your chosen places into a perfect itinerary...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final result = await ApiService.generateItinerary(
          days: days,
          budget: budget,
          interests: ['Custom trip'],
          travelWith: travelWith,
          startingLocation: startingLocation,
          customPlaces: places,
          planningMode: 'custom',
        );

        if (context.mounted) Navigator.pop(context);

        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItineraryScreen(
                itinerary: result.itinerary,
                days: days,
                budget: budget,
                interests: ['Custom trip'],
                travelWith: travelWith,
                startingLocation: startingLocation,
                weatherData: result.weatherData,
                budgetData: result.budgetData,
              ),
            ),
          );
        }
      }),
    );
  }
}

class _QuickQuizSheet extends StatefulWidget {
  final Function(int, String, String, String, List<String>) onSubmit;
  const _QuickQuizSheet({required this.onSubmit});

  @override
  State<_QuickQuizSheet> createState() => _QuickQuizSheetState();
}

class _QuickQuizSheetState extends State<_QuickQuizSheet> {
  int days = 3;
  String budget = 'Mid-range';
  String travelWith = 'Solo';
  String startingLocation = 'Colombo & West Coast';
  List<String> selectedPlaces = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick trip details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Days
                  _label('How many days?'),
                  Row(
                    children: [
                      Text(
                        '$days days',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ThemeProvider.primaryLight,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: days.toDouble(),
                          min: 1,
                          max: 14,
                          divisions: 13,
                          activeColor: ThemeProvider.primaryLight,
                          onChanged: (v) =>
                              setState(() => days = v.toInt()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Budget
                  _label('Budget level'),
                  _chipRow(
                    ['Budget', 'Mid-range', 'Luxury'],
                    budget,
                    (v) => setState(() => budget = v),
                  ),
                  const SizedBox(height: 16),

                  // Travel with
                  _label('Travelling with'),
                  _chipRow(
                    ['Solo', 'Couple', 'Family', 'Friends'],
                    travelWith,
                    (v) => setState(() => travelWith = v),
                  ),
                  const SizedBox(height: 16),

                  // Starting location
                  _label('Starting region'),
                  _chipRow(
                    [
                      'Colombo & West Coast',
                      'Hill Country',
                      'South Coast',
                      'Cultural Triangle',
                      'East Coast',
                      'Wildlife Zone',
                    ],
                    startingLocation,
                    (v) => setState(() => startingLocation = v),
                  ),
                  const SizedBox(height: 24),

                  // Pick places button
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push<List<String>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlacePickerScreen(
                            days: days,
                            budget: budget,
                            interests: [],
                            travelWith: travelWith,
                            startingLocation: startingLocation,
                          ),
                        ),
                      );
                      if (result != null) {
                        setState(() => selectedPlaces = result);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: selectedPlaces.isEmpty
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selectedPlaces.isEmpty
                              ? const Color(0xFF93C5FD)
                              : ThemeProvider.primaryLight,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedPlaces.isEmpty
                                ? Icons.add_location_alt_rounded
                                : Icons.check_circle_rounded,
                            color: ThemeProvider.primaryLight,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedPlaces.isEmpty
                                  ? 'Pick your places'
                                  : '${selectedPlaces.length} places selected: ${selectedPlaces.take(3).join(", ")}${selectedPlaces.length > 3 ? "..." : ""}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeProvider.primaryLight,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: ThemeProvider.primaryLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Generate button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                  top: BorderSide(color: Color(0xFFEEF0F8))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: selectedPlaces.isNotEmpty
                    ? () => widget.onSubmit(days, budget,
                        travelWith, startingLocation, selectedPlaces)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeProvider.primaryLight,
                  disabledBackgroundColor: const Color(0xFFE2E8F0),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Generate my custom plan ✨',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _chipRow(
      List<String> options, String selected, Function(String) onTap) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final isSel = selected == o;
        return GestureDetector(
          onTap: () => onTap(o),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSel
                  ? ThemeProvider.primaryLight
                  : const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSel
                    ? ThemeProvider.primaryLight
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              o,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color:
                    isSel ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}