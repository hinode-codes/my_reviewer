import 'package:material_ui/material_ui.dart';

enum QuizIconCategory {
  all,
  study,
  science,
  math,
  biology,
  tech,
  humanities,
  business,
  arts,
}

typedef QuizIconEntry = ({
  String key,
  String label,
  IconData icon,
  QuizIconCategory category,
});

abstract final class MaterialIconCatalog {
  static const String defaultIconKey = 'style_rounded';

  static IconData resolve(String reference) {
    return _byKey[reference] ?? Icons.style_rounded;
  }

  static final Map<String, IconData> _byKey = Map.unmodifiable({
    for (final entry in entries) entry.key: entry.icon,
  });

  static const List<QuizIconEntry> entries = [
    // Study & Knowledge (16)
    (
      key: 'style_rounded',
      label: 'Cards',
      icon: Icons.style_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'school_rounded',
      label: 'Academy',
      icon: Icons.school_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'menu_book_rounded',
      label: 'Textbook',
      icon: Icons.menu_book_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'auto_stories_rounded',
      label: 'Stories',
      icon: Icons.auto_stories_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'bookmark_rounded',
      label: 'Bookmark',
      icon: Icons.bookmark_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'quiz_rounded',
      label: 'Quiz',
      icon: Icons.quiz_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'psychology_rounded',
      label: 'Mind',
      icon: Icons.psychology_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'psychology_alt_rounded',
      label: 'Thinking',
      icon: Icons.psychology_alt_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'lightbulb_rounded',
      label: 'Idea',
      icon: Icons.lightbulb_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'auto_awesome_rounded',
      label: 'Sparkles',
      icon: Icons.auto_awesome_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'bolt_rounded',
      label: 'Quick Drill',
      icon: Icons.bolt_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'star_rounded',
      label: 'Star',
      icon: Icons.star_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'emoji_events_rounded',
      label: 'Trophy',
      icon: Icons.emoji_events_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'workspace_premium_rounded',
      label: 'Honors',
      icon: Icons.workspace_premium_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'history_edu_rounded',
      label: 'Quill',
      icon: Icons.history_edu_rounded,
      category: QuizIconCategory.study,
    ),
    (
      key: 'edit_note_rounded',
      label: 'Notes',
      icon: Icons.edit_note_rounded,
      category: QuizIconCategory.study,
    ),

    // Science & Space (16)
    (
      key: 'science_rounded',
      label: 'Chemistry',
      icon: Icons.science_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'biotech_rounded',
      label: 'Microscope',
      icon: Icons.biotech_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'rocket_launch_rounded',
      label: 'Rocket',
      icon: Icons.rocket_launch_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'public_rounded',
      label: 'Earth',
      icon: Icons.public_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'travel_explore_rounded',
      label: 'Geography',
      icon: Icons.travel_explore_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'satellite_alt_rounded',
      label: 'Satellite',
      icon: Icons.satellite_alt_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'wb_sunny_rounded',
      label: 'Solar',
      icon: Icons.wb_sunny_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'dark_mode_rounded',
      label: 'Astronomy',
      icon: Icons.dark_mode_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'volcano_rounded',
      label: 'Volcano',
      icon: Icons.volcano_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'terrain_rounded',
      label: 'Geology',
      icon: Icons.terrain_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'water_drop_rounded',
      label: 'Water',
      icon: Icons.water_drop_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'air_rounded',
      label: 'Weather',
      icon: Icons.air_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'local_fire_department_rounded',
      label: 'Thermal',
      icon: Icons.local_fire_department_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'thermostat_rounded',
      label: 'Temperature',
      icon: Icons.thermostat_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'electric_bolt_rounded',
      label: 'Physics',
      icon: Icons.electric_bolt_rounded,
      category: QuizIconCategory.science,
    ),
    (
      key: 'explore_rounded',
      label: 'Compass',
      icon: Icons.explore_rounded,
      category: QuizIconCategory.science,
    ),

    // Math & Logic (10)
    (
      key: 'calculate_rounded',
      label: 'Arithmetic',
      icon: Icons.calculate_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'functions_rounded',
      label: 'Calculus',
      icon: Icons.functions_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'percent_rounded',
      label: 'Percent',
      icon: Icons.percent_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'square_foot_rounded',
      label: 'Geometry',
      icon: Icons.square_foot_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'straighten_rounded',
      label: 'Measure',
      icon: Icons.straighten_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'architecture_rounded',
      label: 'Drafting',
      icon: Icons.architecture_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'pie_chart_rounded',
      label: 'Probability',
      icon: Icons.pie_chart_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'bar_chart_rounded',
      label: 'Statistics',
      icon: Icons.bar_chart_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'show_chart_rounded',
      label: 'Graphs',
      icon: Icons.show_chart_rounded,
      category: QuizIconCategory.math,
    ),
    (
      key: 'extension_rounded',
      label: 'Logic',
      icon: Icons.extension_rounded,
      category: QuizIconCategory.math,
    ),

    // Biology, Health & Nature (16)
    (
      key: 'favorite_rounded',
      label: 'Heart',
      icon: Icons.favorite_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'monitor_heart_rounded',
      label: 'Cardiology',
      icon: Icons.monitor_heart_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'medical_services_rounded',
      label: 'Medicine',
      icon: Icons.medical_services_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'medication_rounded',
      label: 'Pharmacy',
      icon: Icons.medication_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'vaccines_rounded',
      label: 'Immunology',
      icon: Icons.vaccines_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'healing_rounded',
      label: 'First Aid',
      icon: Icons.healing_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'bloodtype_rounded',
      label: 'Hematology',
      icon: Icons.bloodtype_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'visibility_rounded',
      label: 'Vision',
      icon: Icons.visibility_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'hearing_rounded',
      label: 'Hearing',
      icon: Icons.hearing_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'eco_rounded',
      label: 'Ecology',
      icon: Icons.eco_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'park_rounded',
      label: 'Trees',
      icon: Icons.park_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'forest_rounded',
      label: 'Forest',
      icon: Icons.forest_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'local_florist_rounded',
      label: 'Botany',
      icon: Icons.local_florist_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'pets_rounded',
      label: 'Zoology',
      icon: Icons.pets_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'cruelty_free_rounded',
      label: 'Fauna',
      icon: Icons.cruelty_free_rounded,
      category: QuizIconCategory.biology,
    ),
    (
      key: 'bug_report_rounded',
      label: 'Insects',
      icon: Icons.bug_report_rounded,
      category: QuizIconCategory.biology,
    ),

    // Tech & Engineering (14)
    (
      key: 'code_rounded',
      label: 'Code',
      icon: Icons.code_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'terminal_rounded',
      label: 'Terminal',
      icon: Icons.terminal_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'data_object_rounded',
      label: 'Objects',
      icon: Icons.data_object_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'memory_rounded',
      label: 'Hardware',
      icon: Icons.memory_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'developer_board_rounded',
      label: 'Circuits',
      icon: Icons.developer_board_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'storage_rounded',
      label: 'Database',
      icon: Icons.storage_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'cloud_rounded',
      label: 'Cloud',
      icon: Icons.cloud_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'hub_rounded',
      label: 'Networks',
      icon: Icons.hub_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'security_rounded',
      label: 'Security',
      icon: Icons.security_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'key_rounded',
      label: 'Crypto',
      icon: Icons.key_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'smart_toy_rounded',
      label: 'Robotics',
      icon: Icons.smart_toy_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'rocket_rounded',
      label: 'Aerospace',
      icon: Icons.rocket_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'engineering_rounded',
      label: 'Engineering',
      icon: Icons.engineering_rounded,
      category: QuizIconCategory.tech,
    ),
    (
      key: 'build_rounded',
      label: 'Mechanics',
      icon: Icons.build_rounded,
      category: QuizIconCategory.tech,
    ),

    // Languages, History & Law (12)
    (
      key: 'translate_rounded',
      label: 'Translate',
      icon: Icons.translate_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'language_rounded',
      label: 'Languages',
      icon: Icons.language_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'abc_rounded',
      label: 'Vocabulary',
      icon: Icons.abc_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'spellcheck_rounded',
      label: 'Grammar',
      icon: Icons.spellcheck_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'record_voice_over_rounded',
      label: 'Speaking',
      icon: Icons.record_voice_over_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'format_quote_rounded',
      label: 'Literature',
      icon: Icons.format_quote_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'gavel_rounded',
      label: 'Law',
      icon: Icons.gavel_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'balance_rounded',
      label: 'Ethics',
      icon: Icons.balance_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'account_balance_rounded',
      label: 'Civics',
      icon: Icons.account_balance_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'museum_rounded',
      label: 'Museum',
      icon: Icons.museum_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'castle_rounded',
      label: 'History',
      icon: Icons.castle_rounded,
      category: QuizIconCategory.humanities,
    ),
    (
      key: 'diversity_3_rounded',
      label: 'Sociology',
      icon: Icons.diversity_3_rounded,
      category: QuizIconCategory.humanities,
    ),

    // Business & Finance (8)
    (
      key: 'payments_rounded',
      label: 'Economics',
      icon: Icons.payments_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'savings_rounded',
      label: 'Savings',
      icon: Icons.savings_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'trending_up_rounded',
      label: 'Markets',
      icon: Icons.trending_up_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'insights_rounded',
      label: 'Strategy',
      icon: Icons.insights_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'business_center_rounded',
      label: 'Management',
      icon: Icons.business_center_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'storefront_rounded',
      label: 'Commerce',
      icon: Icons.storefront_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'handshake_rounded',
      label: 'Deals',
      icon: Icons.handshake_rounded,
      category: QuizIconCategory.business,
    ),
    (
      key: 'campaign_rounded',
      label: 'Marketing',
      icon: Icons.campaign_rounded,
      category: QuizIconCategory.business,
    ),

    // Arts, Music, Food & Lifestyle (12)
    (
      key: 'palette_rounded',
      label: 'Palette',
      icon: Icons.palette_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'brush_rounded',
      label: 'Painting',
      icon: Icons.brush_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'camera_alt_rounded',
      label: 'Photo',
      icon: Icons.camera_alt_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'movie_rounded',
      label: 'Cinema',
      icon: Icons.movie_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'music_note_rounded',
      label: 'Music',
      icon: Icons.music_note_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'piano_rounded',
      label: 'Piano',
      icon: Icons.piano_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'headphones_rounded',
      label: 'Audio',
      icon: Icons.headphones_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'sports_esports_rounded',
      label: 'Gaming',
      icon: Icons.sports_esports_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'restaurant_rounded',
      label: 'Culinary',
      icon: Icons.restaurant_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'local_cafe_rounded',
      label: 'Cafe',
      icon: Icons.local_cafe_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'bakery_dining_rounded',
      label: 'Baking',
      icon: Icons.bakery_dining_rounded,
      category: QuizIconCategory.arts,
    ),
    (
      key: 'flight_rounded',
      label: 'Travel',
      icon: Icons.flight_rounded,
      category: QuizIconCategory.arts,
    ),
  ];
}
