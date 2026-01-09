import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ConversionRecord {
  final String category;
  final double inputValue;
  final String fromUnit;
  final double outputValue;
  final String toUnit;
  final DateTime timestamp;

  ConversionRecord({
    required this.category,
    required this.inputValue,
    required this.fromUnit,
    required this.outputValue,
    required this.toUnit,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'inputValue': inputValue,
      'fromUnit': fromUnit,
      'outputValue': outputValue,
      'toUnit': toUnit,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ConversionRecord.fromMap(Map<String, dynamic> map) {
    return ConversionRecord(
      category: map['category'],
      inputValue: map['inputValue'],
      fromUnit: map['fromUnit'],
      outputValue: map['outputValue'],
      toUnit: map['toUnit'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Dark mode state
  bool _isDarkMode = false;
  
  // Theme colors for light and dark mode - UPDATED WITH REQUESTED COLORS
  final Map<String, Color> _lightThemeColors = {
    'primary': Color(0xFF000106),      // Dark Blue from request
    'secondary': Color(0xFF00B7DC),    // Light Blue from request
    'background': Color(0xFFF5F9FA),   // Very Light Blue Background
    'card': Color(0xFFFFFFFF),         // White Card
    'text': Color(0xFF000106),         // Dark Blue Text
    'textSecondary': Color(0xFF5D6D7E), // Gray Blue Text
    'surface': Color(0xFFEAF2F8),      // Light Blue Surface
    'error': Color(0xFFE74C3C),        // Red
    'shadowLightBlue': Color(0xFF00B7DC).withOpacity(0.3), // Light Blue Shadow
  };
  
  final Map<String, Color> _darkThemeColors = {
    'primary': Color(0xFF4DA8DA),      // Light Blue
    'secondary': Color(0xFF00B7DC),    // Light Blue from request
    'background': Color(0xFF1A1A2E),   // Dark Blue Background
    'card': Color(0xFF16213E),         // Dark Card
    'text': Color(0xFFFFFFFF),         // WHITE Text for dark mode
    'textSecondary': Color(0xFFCCCCCC), // Light Gray Text for dark mode
    'surface': Color(0xFF0F3460),      // Dark Surface
    'error': Color(0xFFFF8C8C),        // Light Red
    'shadowLightBlue': Color(0xFF00B7DC).withOpacity(0.4), // Light Blue Shadow for dark mode
  };

  // Get current theme colors based on mode
  Map<String, Color> get _colors => _isDarkMode ? _darkThemeColors : _lightThemeColors;

  // Conversion categories
  final List<String> categories = [
    'Length',
    'Weight',
    'Temperature',
    'Area',
    'Volume',
    'Speed',
    'Time',
    'Digital Storage'
  ];

  String selectedCategory = 'Length';
  String fromUnit = 'Meter';
  String toUnit = 'Kilometer';
  double inputValue = 1.0;
  double outputValue = 0.0;

  // History storage (still used for recent conversions but not shown in drawer)

  // Unit definitions
  final Map<String, List<String>> units = {
    'Length': [
      'Meter',
      'Kilometer',
      'Centimeter',
      'Millimeter',
      'Mile',
      'Foot',
      'Inch',
      'Yard'
    ],
    'Weight': ['Kilogram', 'Gram', 'Milligram', 'Pound', 'Ounce', 'Ton'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'Area': [
      'Square Meter',
      'Square Kilometer',
      'Square Foot',
      'Hectare',
      'Acre',
      'Square Mile'
    ],
    'Volume': [
      'Liter',
      'Milliliter',
      'Gallon',
      'Cubic Meter',
      'Cubic Foot',
      'Cubic Inch'
    ],
    'Speed': ['Meter/Second', 'Kilometer/Hour', 'Mile/Hour', 'Knot', 'Mach'],
    'Time': ['Second', 'Minute', 'Hour', 'Day', 'Week', 'Month', 'Year'],
    'Digital Storage': [
      'Byte',
      'Kilobyte',
      'Megabyte',
      'Gigabyte',
      'Terabyte',
      'Petabyte'
    ],
  };

  final Map<String, Map<String, double>> conversionFactors = {
    'Length': {
      'Meter': 1.0,
      'Kilometer': 1000.0,
      'Centimeter': 0.01,
      'Millimeter': 0.001,
      'Mile': 1609.34,
      'Foot': 0.3048,
      'Inch': 0.0254,
      'Yard': 0.9144,
    },
    'Weight': {
      'Kilogram': 1.0,
      'Gram': 0.001,
      'Milligram': 0.000001,
      'Pound': 0.453592,
      'Ounce': 0.0283495,
      'Ton': 1000.0,
    },
    'Temperature': {'Celsius': 0.0, 'Fahrenheit': 0.0, 'Kelvin': 0.0},
    'Area': {
      'Square Meter': 1.0,
      'Square Kilometer': 1000000.0,
      'Square Foot': 0.092903,
      'Hectare': 10000.0,
      'Acre': 4046.86,
      'Square Mile': 2589988.11,
    },
    'Volume': {
      'Liter': 1.0,
      'Milliliter': 0.001,
      'Gallon': 3.78541,
      'Cubic Meter': 1000.0,
      'Cubic Foot': 28.3168,
      'Cubic Inch': 0.0163871,
    },
    'Speed': {
      'Meter/Second': 1.0,
      'Kilometer/Hour': 0.277778,
      'Mile/Hour': 0.44704,
      'Knot': 0.514444,
      'Mach': 340.3,
    },
    'Time': {
      'Second': 1.0,
      'Minute': 60.0,
      'Hour': 3600.0,
      'Day': 86400.0,
      'Week': 604800.0,
      'Month': 2592000.0, // 30 days
      'Year': 31536000.0, // 365 days
    },
    'Digital Storage': {
      'Byte': 1.0,
      'Kilobyte': 1024.0,
      'Megabyte': 1048576.0,
      'Gigabyte': 1073741824.0,
      'Terabyte': 1099511627776.0,
      'Petabyte': 1125899906842624.0,
    },
  };

  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _inputController.text = '1';
    _initializeDefaultValues();
    _loadThemePreference();
  }

  void _loadThemePreference() {
    setState(() {
      _isDarkMode = false;
    });
    
    _updateSystemOverlayStyle();
  }

  void _updateSystemOverlayStyle() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: _colors['background']!,
        systemNavigationBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );
  }

  void _saveThemePreference() {
    // In production, save to SharedPreferences
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      _updateSystemOverlayStyle();
      _saveThemePreference();
    });
  }

  void _initializeDefaultValues() {
    fromUnit = units[selectedCategory]![0];
    toUnit = units[selectedCategory]![1];
    _performConversion();
  }

  void _saveHistory() {
    // History saving logic
  }

  void _performConversion() {
    if (selectedCategory == 'Temperature') {
      _convertTemperature();
    } else {
      _convertStandard();
    }
    _saveHistory();
  }

  void _convertStandard() {
    final fromFactor = conversionFactors[selectedCategory]![fromUnit]!;
    final toFactor = conversionFactors[selectedCategory]![toUnit]!;

    setState(() {
      outputValue = (inputValue * fromFactor) / toFactor;
    });
  }

  void _convertTemperature() {
    setState(() {
      if (fromUnit == 'Celsius') {
        if (toUnit == 'Fahrenheit') {
          outputValue = (inputValue * 9 / 5) + 32;
        } else if (toUnit == 'Kelvin') {
          outputValue = inputValue + 273.15;
        } else {
          outputValue = inputValue;
        }
      } else if (fromUnit == 'Fahrenheit') {
        if (toUnit == 'Celsius') {
          outputValue = (inputValue - 32) * 5 / 9;
        } else if (toUnit == 'Kelvin') {
          outputValue = (inputValue - 32) * 5 / 9 + 273.15;
        } else {
          outputValue = inputValue;
        }
      } else if (fromUnit == 'Kelvin') {
        if (toUnit == 'Celsius') {
          outputValue = inputValue - 273.15;
        } else if (toUnit == 'Fahrenheit') {
          outputValue = (inputValue - 273.15) * 9 / 5 + 32;
        } else {
          outputValue = inputValue;
        }
      }
    });
  }

  void _swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
      _performConversion();
    });
  }

  // Share App function using share_plus package
  void _shareApp() async {
    final message = "🚀 Unit Converter - The Ultimate Conversion App!\n\n"
                    "📱 Features:\n"
                    "• Convert between multiple units\n"
                    "• Length, Weight, Temperature, Area, Volume\n"
                    "• Speed, Time, Digital Storage\n"
                    "• Clean and intuitive interface\n"
                    "• Dark/Light mode\n"
                    "• Works offline\n"
                    "• 100% Free - No Ads!\n\n"
                    "Download it now and make conversions easy!";
    
    try {
      await Share.share(
        message,
        subject: 'Unit Converter App - Amazing Conversion Tool',
      );
    } catch (e) {
      // Show a more user-friendly error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to share. Please try again.'),
          backgroundColor: _colors['error'],
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Open Privacy Policy directly in browser
  Future<void> _openPrivacyPolicy() async {
    const url = 'https://doc-hosting.flycricket.io/unit-converter-privacy-policy/4d7e525c-b90a-4092-85a7-72e922c20464/privacy';
    
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Cannot open browser. Please check your internet connection.'),
            backgroundColor: _colors['error'],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to open privacy policy.'),
          backgroundColor: _colors['error'],
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Unit Converter',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: _colors['text'],
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: _colors['card'],
        elevation: 8,
        shadowColor: _colors['shadowLightBlue'],
        iconTheme: IconThemeData(color: _colors['text']),
        actions: [
          // Dark mode toggle in app bar
          IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: _colors['text'],
            ),
            onPressed: _toggleDarkMode,
            tooltip: _isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          ),
          // More options dropdown menu
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: _colors['text']),
            tooltip: 'More Options',
            color: _colors['card'],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: _colors['surface']!),
            ),
            elevation: 8,
            shadowColor: _colors['shadowLightBlue'],
            onSelected: (value) {
              switch (value) {
                case 'share':
                  _shareApp();
                  break;
                case 'privacy':
                  _openPrivacyPolicy();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'share',
                child: Row(
                  children: [
                    Icon(
                      Icons.share,
                      color: _colors['primary'],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Share App',
                      style: TextStyle(color: _colors['text']),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'privacy',
                child: Row(
                  children: [
                    Icon(
                      Icons.privacy_tip,
                      color: _colors['primary'],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Privacy Policy',
                      style: TextStyle(color: _colors['text']),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      backgroundColor: _colors['background'],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Selection Card
              _buildCategoryCard(),
              
              const SizedBox(height: 24),
              
              // Main Conversion Card
              _buildConversionCard(),
              
              const SizedBox(height: 24),
              
              // Theme indicator
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _colors['surface'],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _colors['primary']!.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: _colors['shadowLightBlue']!,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isDarkMode ? Icons.nightlight_round : Icons.wb_sunny,
                      color: _colors['primary'],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isDarkMode ? 'Dark Mode Active' : 'Light Mode Active',
                      style: TextStyle(
                        color: _colors['text'],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _colors['primary'],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: _colors['card'],
      shadowColor: _colors['shadowLightBlue'],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: _colors['primary'], size: 24),
                const SizedBox(width: 12),
                Text(
                  'Select Category',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _colors['primary'],
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Category Dropdown with shadow
            Container(
              decoration: BoxDecoration(
                color: _colors['surface'],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _colors['primary']!.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: _colors['shadowLightBlue']!,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<String>(
                value: selectedCategory,
                onChanged: (newCategory) {
                  if (newCategory != null) {
                    setState(() {
                      selectedCategory = newCategory;
                      fromUnit = units[newCategory]![0];
                      toUnit = units[newCategory]![1];
                      _performConversion();
                      _inputFocusNode.requestFocus();
                    });
                  }
                },
                isExpanded: true,
                underline: const SizedBox(),
                icon: Icon(Icons.arrow_drop_down, color: _colors['primary']),
                dropdownColor: _colors['card'],
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Row(
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          color: _getCategoryColor(category),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          category,
                          style: TextStyle(
                            color: _colors['text'],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                selectedItemBuilder: (context) {
                  return categories.map((category) {
                    return Container(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Icon(
                            _getCategoryIcon(category),
                            color: _getCategoryColor(category),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            category,
                            style: TextStyle(
                              color: _colors['primary'],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            const SizedBox(height: 12),
            // Current category info with shadow
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getCategoryColor(selectedCategory).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _colors['shadowLightBlue']!,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(selectedCategory),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _colors['shadowLightBlue']!,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _getCategoryIcon(selectedCategory),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedCategory,
                          style: TextStyle(
                            color: _colors['text'],
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${units[selectedCategory]!.length} units available',
                          style: TextStyle(
                            color: _colors['textSecondary'],
                            fontSize: 12,
                          ),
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
    );
  }

  Widget _buildConversionCard() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: _colors['card'],
      shadowColor: _colors['shadowLightBlue'],
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // From Section
            _buildConversionSection(
              title: 'FROM',
              value: inputValue.toString(),
              unit: fromUnit,
              isInput: true,
              color: _colors['primary']!,
            ),
            
            // Swap Button with shadow
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _colors['shadowLightBlue']!,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    onPressed: _swapUnits,
                    backgroundColor: _colors['primary'],
                    foregroundColor: Colors.white,
                    elevation: 0,
                    child: const Icon(Icons.swap_vert, size: 24),
                  ),
                ),
              ),
            ),
            
            // To Section
            _buildConversionSection(
              title: 'TO',
              value: _formatOutput(outputValue),
              unit: toUnit,
              isInput: false,
              color: _colors['secondary']!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversionSection({
    required String title,
    required String value,
    required String unit,
    required bool isInput,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: color.withOpacity(_isDarkMode ? 0.1 : 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(_isDarkMode ? 0.3 : 0.2)),
            boxShadow: [
              BoxShadow(
                color: _colors['shadowLightBlue']!,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (isInput)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _colors['shadowLightBlue']!,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _inputController,
                      focusNode: _inputFocusNode,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: color.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: color.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: color),
                        ),
                        filled: true,
                        fillColor: _colors['surface'],
                        hintText: 'Enter value',
                        hintStyle: TextStyle(color: _colors['textSecondary']),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      cursorColor: color,
                      onChanged: (value) {
                        final parsedValue = double.tryParse(value) ?? 0.0;
                        setState(() {
                          inputValue = parsedValue;
                        });
                        if (value.isNotEmpty && parsedValue != 0) {
                          _performConversion();
                        }
                      },
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: value));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Copied $value $unit to clipboard'),
                          backgroundColor: color,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _colors['surface'],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: _colors['shadowLightBlue']!,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            value,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to copy',
                            style: TextStyle(
                              fontSize: 10,
                              color: color.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _buildUnitSelector(
                  value: unit,
                  onChanged: (newValue) {
                    setState(() {
                      if (isInput) {
                        fromUnit = newValue!;
                      } else {
                        toUnit = newValue!;
                      }
                    });
                    _performConversion();
                  },
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitSelector({
    required String value,
    required ValueChanged<String?> onChanged,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _colors['surface'],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: _colors['shadowLightBlue']!,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: color),
        dropdownColor: _colors['card'],
        items: units[selectedCategory]!.map((unit) {
          return DropdownMenuItem<String>(
            value: unit,
            child: Text(
              unit,
              style: TextStyle(
                color: _colors['text'],
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        selectedItemBuilder: (context) {
          return units[selectedCategory]!.map((unit) {
            return Container(
              alignment: Alignment.centerLeft,
              child: Text(
                unit,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList();
        },
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'Length': Color(0xFF000106),      // Dark Blue
      'Weight': Color(0xFF00B7DC),      // Light Blue
      'Temperature': Color(0xFFE74C3C), // Red
      'Area': Color(0xFF9B59B6),        // Purple
      'Volume': Color(0xFF3498DB),      // Bright Blue
      'Speed': Color(0xFF2ECC71),       // Green
      'Time': Color(0xFFF39C12),        // Orange
      'Digital Storage': Color(0xFF34495E), // Dark Gray Blue
    };
    return colors[category] ?? _colors['primary']!;
  }

  IconData _getCategoryIcon(String category) {
    final icons = {
      'Length': Icons.straighten,
      'Weight': Icons.scale,
      'Temperature': Icons.thermostat,
      'Area': Icons.crop_square,
      'Volume': Icons.water_drop,
      'Speed': Icons.speed,
      'Time': Icons.access_time,
      'Digital Storage': Icons.sd_storage,
    };
    return icons[category] ?? Icons.category;
  }

  String _formatOutput(double value) {
    if (value == 0) return '0';

    if (value.abs() >= 1000000) {
      return NumberFormat.compactCurrency(
        decimalDigits: 2,
        symbol: '',
      ).format(value);
    } else if (value.abs() >= 1000) {
      return NumberFormat('#,##0.00').format(value);
    } else if (value.abs() >= 1) {
      return NumberFormat('#,##0.00').format(value);
    } else if (value.abs() >= 0.001) {
      return NumberFormat('#,##0.00000').format(value);
    } else {
      return value.toStringAsExponential(4);
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }
}