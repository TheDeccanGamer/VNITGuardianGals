import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';


void main() {
  runApp(const GuardiansGirlsApp());
}

class GuardiansGirlsApp extends StatelessWidget {
  const GuardiansGirlsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guardians Girls App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFE9E3F9),
        scaffoldBackgroundColor: const Color(0xFFF3EFFA),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF8265A7)),
          bodyMedium: TextStyle(color: Color(0xFF8265A7)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _pageIndex = 1; // Default to Attendance tab
  late Widget _page;

  double _fillPercent = 0.0;
  Timer? _fillTimer;
  bool _sosActivated = false;
  bool _slideAvailable = false;
  bool _showCentralSOS = true;

  String? _openedPanel;

  late AnimationController _slideRightController;
  late Animation<Offset> _slideRightAnimation;
  late AnimationController _slideLeftController;
  late Animation<Offset> _slideLeftAnimation;
  late AnimationController _slideUpController;
  late Animation<Offset> _slideUpAnimation;

  Offset _sosOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _page = _buildPalsPage();

    _slideRightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideRightAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideRightController, curve: Curves.easeInOut));

    _slideLeftController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideLeftAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideLeftController, curve: Curves.easeInOut));

    _slideUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideUpAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideUpController, curve: Curves.easeInOut));
  }

void _changePage(int idx) {
  setState(() {
    _pageIndex = idx;
    if (idx == 0) {
      _page = const PalsScreen();
    } else if (idx == 1)
      _page = const AttendanceScreen();
    else if (idx == 2)
      _page = const SupportScreen();
    else if (idx == 3)
      _page = const LocationScreen();
  });
}


  void _onSOSPressed() {
    if (_sosActivated) {
      _cancelSOS();
      return;
    }

    setState(() {
      _fillPercent = 0.0;
      _sosActivated = false;
      _slideAvailable = false;
      _showCentralSOS = false; // Will animate to center when active
    });
    _closeAllPanels();
    _fillTimer?.cancel();
    _fillTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _fillPercent += 0.05;
        if (_fillPercent >= 1) {
          timer.cancel();
          _activateSOS();
        }
      });
    });
  }

  void _onSOSReleased() {
    _fillTimer?.cancel();
    setState(() {
      if (_fillPercent >= 1) {
        _activateSOS();
      } else {
        _fillPercent = 0.0;
        // Animate back down on quick release
        _cancelSOS(animationOnly: true);
      }
    });
  }

  void _activateSOS() {
    setState(() {
      _sosActivated = true;
      _slideAvailable = true;
      _showCentralSOS = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency message sent!')),
    );
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_slideAvailable) return;
    setState(() {
      _sosOffset += details.delta;
      _sosOffset = Offset(
        _sosOffset.dx.clamp(-70.0, 70.0),
        _sosOffset.dy.clamp(-70.0, 70.0),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_slideAvailable) return;

    final dx = _sosOffset.dx;
    final dy = _sosOffset.dy;

    const slideThreshold = 50;

    if (dy < -slideThreshold) {
      _showPanel('up'); // Medical services
    } else if (dx > slideThreshold)
      _showPanel('right'); // Contacts
    else if (dx < -slideThreshold)
      _showPanel('left'); // Emergency
    else if (dy > slideThreshold)
      _cancelSOS(); // Cancel SOS down swipe
    else if (_openedPanel != null)
      _openSelectedPanel();
    else
      _closeAllPanels();

    setState(() {
      _sosOffset = Offset.zero;
    });
  }

  void _showPanel(String direction) {
    _closeAllPanels();
    setState(() {
      _openedPanel = direction;
    });
    if (direction == 'up') {
      _slideUpController.forward();
    } else if (direction == 'right')
      _slideRightController.forward();
    else if (direction == 'left') _slideLeftController.forward();
  }

  void _openSelectedPanel() {
    if (_openedPanel == 'up') {
      _slideUpController.forward();
    } else if (_openedPanel == 'right')
      _slideRightController.forward();
    else if (_openedPanel == 'left') _slideLeftController.forward();
  }

  void _closeAllPanels() {
    _slideRightController.reset();
    _slideLeftController.reset();
    _slideUpController.reset();
    setState(() {
      _openedPanel = null;
    });
  }

  void _cancelSOS({bool animationOnly = false}) {
    if (animationOnly) {
      // Just animate SOS ball back to bottom without reset
      setState(() {
        _showCentralSOS = false;
      });
    } else {
      setState(() {
        _sosActivated = false;
        _slideAvailable = false;
        _showCentralSOS = false;
        _fillPercent = 0.0;
        _openedPanel = null;
      });
      _closeAllPanels();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('SOS Cancelled')));
    }
  }

  void _onMedicalServicesSelected() {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medical services alert sent!')));
  }

  Widget _contactTile(String label, IconData icon, String number) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF8265A7)),
      title: Text(label, style: const TextStyle(color: Color(0xFF8265A7))),
      subtitle: Text(number, style: const TextStyle(color: Color(0xFF8265A7))),
      trailing: IconButton(
        icon: const Icon(Icons.call, color: Color(0xFFB8A9D9)),
        onPressed: () {
          // TODO: integrate real phone call intent
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Calling $label ($number)...')));
        },
      ),
    );
  }
  
Widget _navButton(String label, IconData icon, int idx) {
  final bool selected = _pageIndex == idx;
  return Expanded(
    child: GestureDetector(
      onTap: () => _changePage(idx),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // already centered
        children: [
          Icon(icon, size: 32, color: selected ? const Color(0xFF8265A7) : const Color(0xFFB8A9D9)),
          const SizedBox(height: 2), // only a little spacing
          Text(
            label,
            style: TextStyle(
                color: selected ? const Color(0xFF8265A7) : const Color(0xFFB8A9D9),
                fontWeight: FontWeight.w600,
                fontSize: 13),
          )
        ],
      ),
    ),
  );
}


  Widget _buildPalsPage() => const Center(
      child: Text('Pals screen\n(Coming Soon)', textAlign: TextAlign.center));

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _page,
          ),
          SlideTransition(
            position: _slideRightAnimation,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 280,
                height: 240,
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 2)
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Contacts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF8265A7))),
                    _contactTile('Lady Rep', Icons.female, '9876543210'),
                    _contactTile('Hostel Warden', Icons.home, '8765432190'),
                    _contactTile('Campus Security', Icons.security, '9123456780'),
                  ],
                ),
              ),
            ),
          ),
          SlideTransition(
            position: _slideLeftAnimation,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 280,
                height: 180,
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 2)
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Emergency', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF8265A7))),
                      const SizedBox(height: 8),
                      _contactTile('Police 100', Icons.local_police, '100'),
                      _contactTile('Medical 102', Icons.local_hospital, '102'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SlideTransition(
            position: _slideUpAnimation,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 220,
                height: 180,
                margin: const EdgeInsets.only(top: 70),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 2)
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Medical Services', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF8265A7))),
                    ElevatedButton(
                      onPressed: _onMedicalServicesSelected,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8265A7), minimumSize: const Size(double.infinity, 40)),
                      child: const Text('Send Medical Alert'),
                    ),
                    const SizedBox(height: 18),
                    const Text('Ambulance: 108', style: TextStyle(color: Color(0xFF8265A7))),
                  ],
                ),
              ),
            ),
          ),
          AnimatedAlign(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            alignment: _showCentralSOS ? Alignment.center : Alignment.bottomCenter,
            child: GestureDetector(
              onPanUpdate: _onDragUpdate,
              onPanEnd: _onDragEnd,
              onTapDown: (_) => _onSOSPressed(),
              onTapUp: (_) => _onSOSReleased(),
              child: Transform.translate(
                offset: _sosOffset,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFB8A9D9),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      width: 90,
                      height: 90,
                    ),
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        value: _fillPercent,
                        strokeWidth: 9,
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8265A7)),
                        backgroundColor: const Color(0xFFE9E3F9),
                      ),
                    ),
                    const Text(
                      'SOS',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8265A7), fontSize: 28, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
      bottomNavigationBar: SafeArea(
  top: false,
  child: Container(
    decoration: BoxDecoration(
      color: const Color(0xFFE9E3F9).withOpacity(0.95),
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32), topRight: Radius.circular(32)),
    ),
    height: 100, // <-- increase a bit as needed
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center, // change to center!
      children: [
        _navButton('Pals', Icons.group, 0),
        _navButton('Support', Icons.headset_mic, 2),
        _navButton('Attendance', Icons.assignment_turned_in, 1),
        _navButton('Location', Icons.location_on, 3),
      ],
    ),
  ),
),

    );
  }
}




class Pal {
  final String name;
  final String id;
  final String profileUrl;
  final String lastLocation;
  final bool inDanger;

  Pal({
    required this.name,
    required this.id,
    required this.profileUrl,
    required this.lastLocation,
    this.inDanger = false,
  });
}

class PalsScreen extends StatefulWidget {
  const PalsScreen({super.key});

  @override
  State<PalsScreen> createState() => _PalsScreenState();
}

class _PalsScreenState extends State<PalsScreen> {
  final List<Pal> allPals = [
    Pal(name: "Aarti Singh", id: "pal001", profileUrl: "", lastLocation: "Hostel E Gate", inDanger: false),
    Pal(name: "Priya Desai", id: "pal002", profileUrl: "", lastLocation: "Canteen", inDanger: true),
    Pal(name: "Riya Gupta", id: "pal003", profileUrl: "", lastLocation: "Sports Ground", inDanger: false),
    Pal(name: "Shivani Menon", id: "pal004", profileUrl: "", lastLocation: "Main Gate", inDanger: false),
    Pal(name: "Simran Arora", id: "pal005", profileUrl: "", lastLocation: "Library", inDanger: false),
  ];

  List<Pal> filteredPals = [];
  List<Pal> myPals = [];

  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    filteredPals = allPals;
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value.toLowerCase();
      filteredPals = allPals.where((pal) =>
          pal.name.toLowerCase().contains(searchQuery) ||
          pal.id.toLowerCase().contains(searchQuery)).toList();
    });
  }

  void _addPal(Pal pal) {
    if (!myPals.contains(pal)) {
      setState(() {
        myPals.add(pal);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("${pal.name} added as your pal")));
    }
  }

  void _showPalDetail(Pal pal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.person, color: pal.inDanger ? Colors.red : Colors.blue),
            const SizedBox(width: 12),
            Expanded(child: Text(pal.name)),
            if (pal.inDanger)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text("In Danger!",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Pal ID: ${pal.id}"),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_pin, size: 18, color: Colors.purple),
                const SizedBox(width: 6),
                const Text("Last Location: "),
                Flexible(
                    child: Text(pal.lastLocation,
                        style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            if (pal.inDanger)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                    "This pal just sent an SOS! Please check their location and provide assistance.",
                    style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        actions: [
          if (!myPals.contains(pal))
            ElevatedButton(
              child: const Text("Add as Pal"),
              onPressed: () {
                Navigator.of(context).pop();
                _addPal(pal);
              },
            ),
          TextButton(
            child: const Text("Close"),
            onPressed: () => Navigator.of(context).pop(),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Pals"),
        backgroundColor: const Color(0xFF8265A7),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: TextField(
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Search pals by name or ID",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text("Your Pals",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8265A7))),
                  const SizedBox(width: 6),
                  Icon(Icons.people_alt, size: 22, color: Colors.purple[200]),
                ],
              ),
            ),
            SizedBox(
              height: 90,
              child: myPals.isEmpty
                  ? Center(
                      child: Text(
                      "No pals added yet",
                      style: TextStyle(color: Colors.purple[200]),
                    ))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: myPals.length,
                      itemBuilder: (context, index) {
                        final pal = myPals[index];
                        return InkWell(
                          onTap: () => _showPalDetail(pal),
                          child: Container(
                            margin:
                                const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: pal.inDanger ? Colors.red[50] : Colors.purple[50],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: pal.inDanger ? Colors.red : Colors.purple,
                                width: 2,
                              ),
                            ),
                            child: Icon(Icons.person,
                                color:
                                    pal.inDanger ? Colors.red : Colors.purple,
                                size: 38),
                          ),
                        );
                      }),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text("Find & Add Pals",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8265A7),
                      )),
                  const SizedBox(width: 6),
                  Icon(Icons.manage_search, size: 22, color: Colors.purple[200]),
                ],
              ),
            ),
            Expanded(
                child: filteredPals.isEmpty
                    ? Center(
                        child: Text(
                        "No pals found",
                        style: TextStyle(color: Colors.purple[200]),
                      ))
                    : ListView.builder(
                        itemCount: filteredPals.length,
                        itemBuilder: (context, index) {
                          final pal = filteredPals[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            elevation: 2,
                            child: ListTile(
                              leading: Icon(Icons.person,
                                  color:
                                      pal.inDanger ? Colors.red : Colors.purple),
                              title: Text(pal.name),
                              subtitle: Text("Last location: ${pal.lastLocation}",
                                  style: TextStyle(
                                      color: pal.inDanger
                                          ? Colors.red
                                          : Colors.purple)),
                              trailing: pal.inDanger
                                  ? Icon(Icons.warning, color: Colors.red[700])
                                  : null,
                              onTap: () => _showPalDetail(pal),
                            ),
                          );
                        }))
          ],
        ),
      ),
    );
  }
}


class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool morningAttendanceGiven = false;
  bool eveningAttendanceGiven = false;
  bool leaveApplied = false;
  bool leaveApproved = false;

  Timer? reminderTimer;

  final TimeOfDay morningStart = const TimeOfDay(hour: 7, minute: 0);
  final TimeOfDay morningEnd = const TimeOfDay(hour: 9, minute: 0);
  final TimeOfDay eveningStart = const TimeOfDay(hour: 19, minute: 0);
  final TimeOfDay eveningEnd = const TimeOfDay(hour: 21, minute: 0);

  // Leave data
  DateTime? leaveOutDate;
  TimeOfDay? leaveOutTime;
  DateTime? leaveInDate;
  TimeOfDay? leaveInTime;

  @override
  void initState() {
    super.initState();
    _startReminderIfNeeded();
  }

  bool _isCurrentTimeInRange(TimeOfDay start, TimeOfDay end) {
    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  void _startReminderIfNeeded() {
    reminderTimer?.cancel();
    if (leaveApproved) return;
    bool needReminder = false;
    if (_isCurrentTimeInRange(morningStart, morningEnd) && !morningAttendanceGiven) {
      needReminder = true;
    } else if (_isCurrentTimeInRange(eveningStart, eveningEnd) && !eveningAttendanceGiven) {
      needReminder = true;
    }
    if (needReminder) {
      reminderTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (leaveApproved) {
          timer.cancel();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder: Please give your biometric attendance')),
        );
      });
    }
  }

  Future<void> _showLeaveDialog() async {
    DateTime tempOutDate = DateTime.now();
    TimeOfDay tempOutTime = TimeOfDay.now();
    DateTime tempInDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay tempInTime = const TimeOfDay(hour: 18, minute: 0);

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Apply for Hostel Leave'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Out Date'),
                    subtitle: Text('${tempOutDate.toLocal()}'.split(' ')[0]),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: tempOutDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (picked != null) {
                          setStateDialog(() {
                            tempOutDate = picked;
                            if (tempInDate.isBefore(tempOutDate)) tempInDate = tempOutDate;
                          });
                        }
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Out Time'),
                    subtitle: Text(tempOutTime.format(context)),
                    trailing: IconButton(
                      icon: const Icon(Icons.access_time),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: tempOutTime,
                        );
                        if (picked != null) {
                          setStateDialog(() { tempOutTime = picked; });
                        }
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('In Date'),
                    subtitle: Text('${tempInDate.toLocal()}'.split(' ')[0]),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: tempInDate,
                          firstDate: tempOutDate,
                          lastDate: DateTime.now().add(const Duration(days: 60)),
                        );
                        if (picked != null) {
                          setStateDialog(() { tempInDate = picked; });
                        }
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('In Time'),
                    subtitle: Text(tempInTime.format(context)),
                    trailing: IconButton(
                      icon: const Icon(Icons.access_time),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: tempInTime,
                        );
                        if (picked != null) {
                          setStateDialog(() { tempInTime = picked; });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
              ElevatedButton(
                child: const Text('Apply'),
                onPressed: () {
                  setState(() {
                    leaveOutDate = tempOutDate;
                    leaveOutTime = tempOutTime;
                    leaveInDate = tempInDate;
                    leaveInTime = tempInTime;
                    leaveApplied = true;
                    leaveApproved = true;
                    morningAttendanceGiven = true;
                    eveningAttendanceGiven = true;
                  });
                  reminderTimer?.cancel();
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Leave Applied:\nOUT: ${tempOutDate.toLocal().toString().split(' ')[0]} ${tempOutTime.format(context)}\n'
                        'IN: ${tempInDate.toLocal().toString().split(' ')[0]} ${tempInTime.format(context)}'
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        });
      },
    );
  }

  void _markMorningAttendance() {
    setState(() {
      morningAttendanceGiven = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Morning attendance marked')),
    );
    _startReminderIfNeeded();
  }

  void _markEveningAttendance() {
    setState(() {
      eveningAttendanceGiven = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Evening attendance marked')),
    );
    _startReminderIfNeeded();
  }

  Widget _attendanceCard({
    required String title,
    required TimeOfDay start,
    required TimeOfDay end,
    required bool attendanceGiven,
    required VoidCallback onMarkAttendance,
  }) {
    bool inTimeSlot = _isCurrentTimeInRange(start, end);
    return Card(
      color: attendanceGiven ? Colors.green[100] : Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: attendanceGiven ? Colors.green[900] : Colors.black,
          ),
        ),
        subtitle: Text(
            'Time slot: ${start.format(context)} - ${end.format(context)}\nStatus: ${attendanceGiven ? 'Present' : inTimeSlot ? 'Pending' : 'Not in time slot'}'),
        trailing: attendanceGiven
            ? const Icon(Icons.check_circle, color: Colors.green)
            : inTimeSlot
                ? ElevatedButton(
                    onPressed: onMarkAttendance,
                    child: const Text('Mark Attendance'),
                  )
                : null,
      ),
    );
  }

  Widget _leaveCard() {
    return Card(
      color: leaveApplied ? Colors.orange[100] : Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: const Text(
          'Hostel Leave Application',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              leaveApplied
                  ? (leaveApproved
                      ? 'Leave approved. Attendance reminders disabled.'
                      : 'Leave request pending approval.')
                  : 'Apply for hostel leave if going out',
            ),
            if (leaveApplied && leaveOutDate != null && leaveInDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'OUT: ${leaveOutDate!.toLocal().toString().split(' ')[0]} ${leaveOutTime?.format(context) ?? ''}\n'
                  'IN: ${leaveInDate!.toLocal().toString().split(' ')[0]} ${leaveInTime?.format(context) ?? ''}',
                  style: const TextStyle(color: Colors.purple),
                ),
              ),
          ],
        ),
        trailing: leaveApplied
            ? leaveApproved
                ? const Icon(Icons.check_circle, color: Colors.orange)
                : const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _showLeaveDialog,
                child: const Text('Apply Leave'),
              ),
      ),
    );
  }

  @override
  void dispose() {
    reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: Colors.purple[200],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _attendanceCard(
            title: 'Morning Biometric Attendance',
            start: morningStart,
            end: morningEnd,
            attendanceGiven: morningAttendanceGiven,
            onMarkAttendance: _markMorningAttendance,
          ),
          _attendanceCard(
            title: 'Evening Biometric Attendance',
            start: eveningStart,
            end: eveningEnd,
            attendanceGiven: eveningAttendanceGiven,
            onMarkAttendance: _markEveningAttendance,
          ),
          const SizedBox(height: 20),
          _leaveCard(),
        ],
      ),
    );
  }
}

/// SUPPORT PAGE
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support'),
        backgroundColor: const Color(0xFF8265A7),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.support_agent, size: 80, color: Color(0xFFB8A9D9)),
              SizedBox(height: 18),
              Text(
                'Need help?\nContact Hostel Office On:\n01234 567890\nOr visit the helpdesk.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, color: Color(0xFF8265A7)),
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// LOCATION PAGE with reminders and alarms
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}
class _LocationScreenState extends State<LocationScreen> {
  Position? _currentPosition;
  final double hostelLat = 21.1458; // VNIT Girls Hostel approx Lat
  final double hostelLng = 79.0882; // VNIT Girls Hostel approx Lng
  double _distanceMeters = 0;
  int _notificationFrequencyMinutes = 5;
  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) return;
    }
    Position p = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = p;
      _distanceMeters = Geolocator.distanceBetween(p.latitude, p.longitude, hostelLat, hostelLng);
    });
  }

  Duration _getEstimatedTime() {
    const walkingSpeedMps = 1.39;
    final seconds = _distanceMeters / walkingSpeedMps;
    return Duration(seconds: seconds.round());
  }

  void _startReminders() {
    final now = DateTime.now();
    final estimatedDuration = _getEstimatedTime();
    final latestLeaveTime = DateTime(now.year, now.month, now.day, 20, 30); // 8:30pm leave
    final inTime = DateTime(now.year, now.month, now.day, 21, 0); // 9pm arrival in time

    if (now.isBefore(latestLeaveTime)) {
      final leaveAlertTime = DateTime(now.year, now.month, now.day, 20, 20); // 8:20 prompt
      if (estimatedDuration > Duration(minutes: 30) && now.isBefore(leaveAlertTime)) {
        _scheduleSingleReminder(leaveAlertTime, "Start now to reach hostel by 9pm.");
      }
    }

    var firstAlarmTime = latestLeaveTime;
    if (now.isAfter(firstAlarmTime)) firstAlarmTime = now.add(Duration(minutes: _notificationFrequencyMinutes));
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(Duration(minutes: _notificationFrequencyMinutes), (timer) {
      if (DateTime.now().isAfter(inTime)) {
        timer.cancel();
      } else {
        _showAlert("Reminder: Please start towards hostel, in-time is 9pm!");
      }
    });
  }

  void _scheduleSingleReminder(DateTime when, String message) {
    final delay = when.difference(DateTime.now());
    if (!delay.isNegative) {
      Timer(delay, () => _showAlert(message));
    }
  }

  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message))
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final distanceKm = (_distanceMeters / 1000).toStringAsFixed(2);
    final durationMinutes = _getEstimatedTime().inMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location & Hostel'),
        backgroundColor: const Color(0xFF8265A7),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              _currentPosition != null
                  ? "Current Location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}"
                  : "Loading location...",
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text("Distance to Hostel: $distanceKm km", style: const TextStyle(fontSize: 22)),
            Text("Estimated walking time: $durationMinutes minutes", style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Alarm frequency (minutes): "),
                DropdownButton<int>(
                  value: _notificationFrequencyMinutes,
                  items: [5, 10, 15, 30].map((val) => DropdownMenuItem(value: val, child: Text("$val"))).toList(),
                  onChanged: (val) {
                    setState(() { _notificationFrequencyMinutes = val!; });
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startReminders,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8265A7)),
              child: const Text("Start Reminders"),
            ),
          ],
        ),
      ),
    );
  }
}
