import 'package:flutter/material.dart';
import 'api_service.dart';
import 'itinerary_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  int selectedDays = 3;
  String selectedBudget = '';
  List<String> selectedInterests = [];
  String selectedTravelWith = '';
  String selectedStartingLocation = '';

  static const _primary = Color(0xFF1A3C34);
  static const _bg = Color(0xFFF7F8FA);

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
    } else {
      _submitQuiz();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage--);
    }
  }

  void _submitQuiz() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: _primary,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Building your itinerary',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Checking real weather and crowd levels for your trip...',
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
      days: selectedDays,
      budget: selectedBudget,
      interests: selectedInterests,
      travelWith: selectedTravelWith,
      startingLocation: selectedStartingLocation,
    );

    if (mounted) Navigator.pop(context);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ItineraryScreen(
            itinerary: result.itinerary,
            days: selectedDays,
            budget: selectedBudget,
            interests: selectedInterests,
            travelWith: selectedTravelWith,
            startingLocation: selectedStartingLocation,
            weatherData: result.weatherData,
          ),
        ),
      );
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return selectedDays > 0;
      case 1:
        return selectedBudget.isNotEmpty;
      case 2:
        return selectedInterests.isNotEmpty;
      case 3:
        return selectedTravelWith.isNotEmpty;
      case 4:
        return selectedStartingLocation.isNotEmpty;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            _currentPage > 0
                ? Icons.arrow_back_ios_rounded
                : Icons.close_rounded,
            size: 20,
            color: const Color(0xFF1A1A2E),
          ),
          onPressed: _currentPage > 0
              ? _prevPage
              : () => Navigator.pop(context),
        ),
        title: Row(
          children: List.generate(5, (i) {
            return Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= _currentPage ? _primary : const Color(0xFFE8EAF0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF0F0F5)),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildDaysPage(),
                _buildBudgetPage(),
                _buildInterestsPage(),
                _buildTravelWithPage(),
                _buildStartingLocationPage(),
              ],
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  // ── PAGE 1: How many days? ──
  Widget _buildDaysPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _stepLabel('Question 1 of 5'),
          const SizedBox(height: 12),
          const Text(
            'How many days\nis your trip?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We will plan the right amount of activities per day.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
          Center(
            child: Column(
              children: [
                Text(
                  '$selectedDays',
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  selectedDays == 1 ? 'day' : 'days',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[400],
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primary,
              inactiveTrackColor: const Color(0xFFE8EAF0),
              thumbColor: _primary,
              overlayColor: _primary.withOpacity(0.1),
              trackHeight: 4,
            ),
            child: Slider(
              value: selectedDays.toDouble(),
              min: 1,
              max: 14,
              divisions: 13,
              onChanged: (val) => setState(() => selectedDays = val.toInt()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '1 day',
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
                Text(
                  '14 days',
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PAGE 2: Budget ──
  Widget _buildBudgetPage() {
    final options = [
      {
        'label': 'Budget',
        'icon': Icons.savings_rounded,
        'desc': 'Guesthouses, street food, local buses',
      },
      {
        'label': 'Mid-range',
        'icon': Icons.account_balance_wallet_rounded,
        'desc': 'Good hotels, mix of restaurants',
      },
      {
        'label': 'Luxury',
        'icon': Icons.diamond_rounded,
        'desc': 'Premium resorts, fine dining, private driver',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _stepLabel('Question 2 of 5'),
          const SizedBox(height: 12),
          const Text(
            'What is your\nbudget level?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          ...options.map((opt) {
            final isSelected = selectedBudget == opt['label'];
            return GestureDetector(
              onTap: () =>
                  setState(() => selectedBudget = opt['label'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? _primary : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? _primary : const Color(0xFFE8EAF0),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.15)
                            : const Color(0xFFF0F7F4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        opt['icon'] as IconData,
                        color: isSelected ? Colors.white : _primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt['label'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            opt['desc'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? Colors.white.withOpacity(0.7)
                                  : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── PAGE 3: Interests ──
  Widget _buildInterestsPage() {
    final interests = [
      {'label': 'Temples', 'icon': Icons.temple_buddhist_rounded},
      {'label': 'Beaches', 'icon': Icons.beach_access_rounded},
      {'label': 'Nature', 'icon': Icons.forest_rounded},
      {'label': 'Wildlife', 'icon': Icons.pets_rounded},
      {'label': 'Local Food', 'icon': Icons.restaurant_rounded},
      {'label': 'Adventure', 'icon': Icons.hiking_rounded},
      {'label': 'History', 'icon': Icons.account_balance_rounded},
      {'label': 'Wellness', 'icon': Icons.spa_rounded},
      {'label': 'Photography', 'icon': Icons.camera_alt_rounded},
      {'label': 'Culture', 'icon': Icons.theater_comedy_rounded},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _stepLabel('Question 3 of 5'),
          const SizedBox(height: 12),
          const Text(
            'What do you\nenjoy most?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pick as many as you like.',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: interests.map((item) {
              final isSelected = selectedInterests.contains(item['label']);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      selectedInterests.remove(item['label']);
                    } else {
                      selectedInterests.add(item['label'] as String);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? _primary : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected ? _primary : const Color(0xFFE8EAF0),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 15,
                        color: isSelected ? Colors.white : _primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1A1A2E),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── PAGE 4: Travelling with ──
  Widget _buildTravelWithPage() {
    final options = [
      {'label': 'Solo', 'icon': Icons.person_rounded, 'desc': 'Just me'},
      {
        'label': 'Couple',
        'icon': Icons.favorite_rounded,
        'desc': 'Me & partner',
      },
      {
        'label': 'Family',
        'icon': Icons.family_restroom_rounded,
        'desc': 'With kids',
      },
      {'label': 'Friends', 'icon': Icons.group_rounded, 'desc': 'Group trip'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _stepLabel('Question 4 of 5'),
          const SizedBox(height: 12),
          const Text(
            'Who are you\ntravelling with?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: options.map((opt) {
              final isSelected = selectedTravelWith == opt['label'];
              return GestureDetector(
                onTap: () =>
                    setState(() => selectedTravelWith = opt['label'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected ? _primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? _primary : const Color(0xFFE8EAF0),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        opt['icon'] as IconData,
                        size: 28,
                        color: isSelected ? Colors.white : _primary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        opt['label'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        opt['desc'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white.withOpacity(0.65)
                              : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── PAGE 5: Starting Location ──
  Widget _buildStartingLocationPage() {
    final locations = [
      {
        'label': 'Colombo & West Coast',
        'icon': Icons.location_city_rounded,
        'desc': 'Colombo, Negombo, Bentota',
      },
      {
        'label': 'Hill Country',
        'icon': Icons.terrain_rounded,
        'desc': 'Kandy, Ella, Nuwara Eliya',
      },
      {
        'label': 'South Coast',
        'icon': Icons.beach_access_rounded,
        'desc': 'Galle, Mirissa, Weligama',
      },
      {
        'label': 'Cultural Triangle',
        'icon': Icons.account_balance_rounded,
        'desc': 'Sigiriya, Dambulla, Polonnaruwa',
      },
      {
        'label': 'East Coast',
        'icon': Icons.waves_rounded,
        'desc': 'Arugam Bay, Trincomalee',
      },
      {
        'label': 'Wildlife Zone',
        'icon': Icons.forest_rounded,
        'desc': 'Yala, Udawalawe, Sinharaja',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _stepLabel('Question 5 of 5'),
          const SizedBox(height: 12),
          const Text(
            'Where do you want\nto start your trip?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We will build your itinerary starting from this region.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          ...locations.map((loc) {
            final isSelected = selectedStartingLocation == loc['label'];
            return GestureDetector(
              onTap: () => setState(
                () => selectedStartingLocation = loc['label'] as String,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected ? _primary : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? _primary : const Color(0xFFE8EAF0),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.15)
                            : const Color(0xFFF0F7F4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        loc['icon'] as IconData,
                        color: isSelected ? Colors.white : _primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc['label'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            loc['desc'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? Colors.white.withOpacity(0.7)
                                  : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _stepLabel(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: _primary,
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0F0F5))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _canProceed() ? _nextPage : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            disabledBackgroundColor: const Color(0xFFE8EAF0),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            _currentPage < 4 ? 'Continue' : 'Generate My Itinerary ✨',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
