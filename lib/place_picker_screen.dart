import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class PlacePickerScreen extends StatefulWidget {
  final int days;
  final String budget;
  final List<String> interests;
  final String travelWith;
  final String startingLocation;

  const PlacePickerScreen({
    super.key,
    required this.days,
    required this.budget,
    required this.interests,
    required this.travelWith,
    required this.startingLocation,
  });

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  List<String> selectedPlaces = [];

  final List<Map<String, dynamic>> allPlaces = [
    {'name': 'Sigiriya', 'region': 'Cultural Triangle', 'icon': Icons.castle_rounded},
    {'name': 'Ella', 'region': 'Hill Country', 'icon': Icons.train_rounded},
    {'name': 'Galle Fort', 'region': 'South Coast', 'icon': Icons.anchor_rounded},
    {'name': 'Yala Safari', 'region': 'Wildlife Zone', 'icon': Icons.pets_rounded},
    {'name': 'Kandy', 'region': 'Hill Country', 'icon': Icons.temple_buddhist_rounded},
    {'name': 'Mirissa Beach', 'region': 'South Coast', 'icon': Icons.beach_access_rounded},
    {'name': 'Dambulla Cave Temple', 'region': 'Cultural Triangle', 'icon': Icons.account_balance_rounded},
    {'name': 'Horton Plains', 'region': 'Hill Country', 'icon': Icons.landscape_rounded},
    {'name': 'Trincomalee', 'region': 'East Coast', 'icon': Icons.waves_rounded},
    {'name': 'Arugam Bay', 'region': 'East Coast', 'icon': Icons.surfing_rounded},
    {'name': 'Polonnaruwa', 'region': 'Cultural Triangle', 'icon': Icons.museum_rounded},
    {'name': 'Udawalawe', 'region': 'Wildlife Zone', 'icon': Icons.forest_rounded},
    {'name': 'Negombo', 'region': 'West Coast', 'icon': Icons.directions_boat_rounded},
    {'name': 'Nuwara Eliya', 'region': 'Hill Country', 'icon': Icons.grass_rounded},
    {'name': 'Pinnawala', 'region': 'West Coast', 'icon': Icons.emoji_nature_rounded},
    {'name': 'Anuradhapura', 'region': 'Cultural Triangle', 'icon': Icons.temple_hindu_rounded},
    {'name': 'Bentota Beach', 'region': 'West Coast', 'icon': Icons.water_rounded},
    {'name': 'Nine Arch Bridge', 'region': 'Hill Country', 'icon': Icons.architecture_rounded},
  ];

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
          'Pick your places',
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
      body: Column(
        children: [
          // Selected count banner
          if (selectedPlaces.isNotEmpty)
            Container(
              width: double.infinity,
              color: ThemeProvider.primaryLight,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
              child: Text(
                '${selectedPlaces.length} place${selectedPlaces.length > 1 ? 's' : ''} selected — tap to deselect',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          // Places grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.3,
              ),
              itemCount: allPlaces.length,
              itemBuilder: (context, index) {
                final place = allPlaces[index];
                final isSelected =
                    selectedPlaces.contains(place['name']);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedPlaces.remove(place['name']);
                      } else {
                        selectedPlaces.add(place['name'] as String);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ThemeProvider.primaryLight
                          : theme.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? ThemeProvider.primaryLight
                            : theme.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withOpacity(0.2)
                                    : theme.iconBg,
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: Icon(
                                place['icon'] as IconData,
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : ThemeProvider.primaryLight,
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          place['name'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : theme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          place['region'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected
                                ? Colors.white.withOpacity(0.75)
                                : theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            decoration: BoxDecoration(
              color: theme.card,
              border: Border(top: BorderSide(color: theme.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: selectedPlaces.isNotEmpty
                    ? () => Navigator.pop(context, selectedPlaces)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeProvider.primaryLight,
                  disabledBackgroundColor: theme.border,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  selectedPlaces.isEmpty
                      ? 'Select at least one place'
                      : 'Build my plan with AI ✨',
                  style: const TextStyle(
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
}