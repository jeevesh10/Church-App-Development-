import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/calendar_event_store.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedMonth = DateTime.now();
  DateTime _today = DateTime.now();
  DateTime? _selectedDate;
  // Events are stored centrally in CalendarEventStore.
  final CalendarEventStore _store = CalendarEventStore.instance;

  final List<String> months = const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  @override
  void initState() {
    super.initState();
    // default select today
    _selectedDate = DateTime(_today.year, _today.month, _today.day);
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
        username: ProfileService.instance.userEmail,
        statusText: 'Calendar',
        actionIconPath: ImageConstant.imgMoreHoriz,
        onActionTap: () {
          NavigatorService.pushNamed(AppRoutes.profilePage);
        },
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2E6AFE),
        onPressed: _addEventDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: _store.notifier,
        builder: (context, _, __) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calendar',
                    style: TextStyleHelper.instance.headline32BoldAlmarai),
                SizedBox(height: 12.h),
                _buildCalendarView(),
                SizedBox(height: 24.h),
                Text('Upcoming Events',
                    style: TextStyleHelper.instance.title18RegularSFUIText),
                SizedBox(height: 16.h),
                Expanded(child: _buildEventsList()),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildCalendarView() {
    final year = _focusedMonth.year;
    final month = _focusedMonth.month;
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final firstWeekday = DateTime(year, month, 1).weekday; // 1 = Mon

    // build grid cells including leading blanks
    final int totalCells = (firstWeekday - 1) + daysInMonth;

    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(10.h),
        boxShadow: [
          BoxShadow(
            color: appTheme.black_900.withOpacity(0.05),
            blurRadius: 10.h,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with month & year pickers and arrows
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _selectMonth,
                    child: Row(
                      children: [
                        Text(months[month - 1],
                            style: TextStyleHelper.instance.title16BoldAlmarai
                                .copyWith(color: const Color(0xFF2E6AFE))),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.h),
                  GestureDetector(
                    onTap: _selectYear,
                    child: Row(
                      children: [
                        Text('$year',
                            style: TextStyleHelper.instance.title16BoldAlmarai
                                .copyWith(color: const Color(0xFF2E6AFE))),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 16),
                    onPressed: _prevMonth,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((d) => Text(d,
                style: TextStyleHelper.instance.body14RegularActor
                    .copyWith(color: appTheme.blue_gray_300)))
                .toList(),
          ),
          SizedBox(height: 16.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8.h,
              crossAxisSpacing: 8.h,
            ),
            itemBuilder: (context, index) {
              // leading blanks
              if (index < firstWeekday - 1) return Container();

              final dayNumber = index - (firstWeekday - 2); // 1-based day
              final cellDate = DateTime(year, month, dayNumber);
              final normalized = _normalize(cellDate);
              final isSelected = _selectedDate != null &&
                  _normalize(_selectedDate!) == normalized;
              final isToday = _normalize(_today) == normalized;
              final hasEvent = _store.eventsByDate.containsKey(normalized) &&
                  _store.eventsByDate[normalized]!.isNotEmpty;

              // Visual priority:
              // selected (filled blue) > today (outlined) > normal
              BoxDecoration decoration;
              if (isSelected) {
                decoration = BoxDecoration(
                  color: const Color(0xFF2E6AFE),
                  borderRadius: BorderRadius.circular(8.h),
                );
              } else if (isToday) {
                // outlined circle for today
                decoration = BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8.h),
                  border:
                  Border.all(color: const Color(0xFF2E6AFE), width: 1.2),
                );
              } else {
                decoration = BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8.h),
                );
              }

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = normalized;
                  });
                },
                child: Container(
                  decoration: decoration,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyleHelper.instance.body14RegularActor
                            .copyWith(
                          color: isSelected ? Colors.white : appTheme.black_900,
                        ),
                      ),
                      if (hasEvent)
                        Container(
                          width: 5.h,
                          height: 5.h,
                          margin: EdgeInsets.only(top: 3.h),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF00C48C),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEventsList() {
    // sort dates ascending
    final sortedDates = _store.eventsByDate.keys.toList()
      ..sort((a, b) => a.compareTo(b));

    if (sortedDates.isEmpty) {
      return Center(
          child: Text("No upcoming events.",
              style: TextStyleHelper.instance.body14RegularActor
                  .copyWith(color: appTheme.blue_gray_300)));
    }

    // Build a flat list but keep date grouping for headers and delete logic.
    return ListView.builder(
      itemCount:
      sortedDates.fold<int>(0, (acc, d) => acc + 1 + _store.eventsByDate[d]!.length),
      itemBuilder: (context, flatIndex) {
        // Walk through groups to map flatIndex -> date/header/event
        int cursor = 0;
        for (final date in sortedDates) {
          // header at cursor
          if (flatIndex == cursor) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text("${date.day} ${months[date.month - 1]} ${date.year}",
                  style: TextStyleHelper.instance.title16BoldAlmarai),
            );
          }
          cursor++;

          // events for this date
          final list = _store.eventsByDate[date]!;
          for (int i = 0; i < list.length; i++) {
            if (flatIndex == cursor) {
              final event = list[i];
              final dismissKey = Key('${date.toIso8601String()}_$i');

              return Dismissible(
                key: dismissKey,
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  _store.deleteEvent(date, i);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Event deleted')));
                },
                child: _eventTile(date, i, event),
              );
            }
            cursor++;
          }
        }

        return const SizedBox(); // should not reach
      },
    );
  }

  Widget _eventTile(DateTime date, int index, Map<String, dynamic> event) {
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(10.h),
        boxShadow: [
          BoxShadow(
              color: appTheme.black_900.withOpacity(0.05),
              blurRadius: 10.h,
              offset: Offset(0, 4.h)),
        ],
      ),
      child: Row(
        children: [
          Container(
              width: 4.h,
              height: 50.h,
              decoration: BoxDecoration(
                  color: event['color'] as Color? ?? const Color(0xFF2E6AFE),
                  borderRadius: BorderRadius.circular(2.h))),
          SizedBox(width: 16.h),
          Expanded(
            child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event['title'] ?? '',
                  style: TextStyleHelper.instance.title16BoldAlmarai),
              SizedBox(height: 4.h),
              Text(event['time'] ?? '',
                  style: TextStyleHelper.instance.body12RegularActor
                      .copyWith(color: appTheme.blue_gray_300)),
              SizedBox(height: 6.h),
              Row(children: [
                Icon(Icons.location_on,
                    size: 12.h, color: appTheme.blue_gray_300),
                SizedBox(width: 4.h),
                Text(event['location'] ?? '',
                    style: TextStyleHelper.instance.body12RegularActor
                        .copyWith(color: appTheme.blue_gray_300)),
              ]),
            ]),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () {
              _store.deleteEvent(date, index);
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Event deleted')));
            },
          ),
        ],
      ),
    );
  }

  // Add event (requires a selected date)
  void _addEventDialog() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a date first")));
      return;
    }

    final titleController = TextEditingController();
    final timeController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            "Add Event (${_selectedDate!.day} ${months[_selectedDate!.month - 1]})"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Event Title")),
            TextField(
                controller: timeController,
                decoration:
                const InputDecoration(labelText: "Time (optional)")),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final normalized = _normalize(_selectedDate!);
              if (titleController.text.trim().isEmpty) return;
              _store.addEvent(
                date: normalized,
                title: titleController.text.trim(),
                time: timeController.text.trim(),
                location: 'Location',
              );
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // Month selector
  Future<void> _selectMonth() async {
    final monthIndex = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Select Month"),
        children: List.generate(
            12,
                (i) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, i + 1),
                child: Text(months[i]))),
      ),
    );
    if (monthIndex != null) {
      setState(() {
        _focusedMonth = DateTime(_focusedMonth.year, monthIndex);
      });
    }
  }

  // Year selector: 1999..2099
  Future<void> _selectYear() async {
    final year = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Select Year"),
        children: List.generate(2099 - 1999 + 1, (i) {
          final yr = 1999 + i;
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, yr),
            child: Text('$yr'),
          );
        }),
      ),
    );
    if (year != null) {
      setState(() => _focusedMonth = DateTime(year, _focusedMonth.month));
    }
  }

  void _prevMonth() {
    setState(() =>
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1));
  }

  void _nextMonth() {
    setState(() =>
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1));
  }

  Widget _buildBottomBar(BuildContext context) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
          activeIconData: Icons.home,
          inactiveIconData: Icons.home_outlined,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.calendar_today,
          inactiveIconData: Icons.calendar_today_outlined,
          title: 'Calendar',
          routeName: AppRoutes.calendarPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.smart_toy,
          inactiveIconData: Icons.smart_toy_outlined,
          title: 'Chat',
          routeName: AppRoutes.chatPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.settings,
          inactiveIconData: Icons.settings_outlined,
          title: 'Settings',
          routeName: AppRoutes.settingsPage,
        ),
      ],
      selectedIndex: 1, // Calendar tab is selected
      onChanged: (index) {
        switch (index) {
          case 0:
            NavigatorService.popAndPushNamed(AppRoutes.activityOverviewScreenInitialPage);
            break;
          case 1:
            NavigatorService.popAndPushNamed(AppRoutes.calendarPage);
            break;
          case 2:
            NavigatorService.popAndPushNamed(AppRoutes.chatPage);
            break;
          case 3:
            NavigatorService.popAndPushNamed(AppRoutes.settingsPage);
            break;
        }
      },
      backgroundImage: null,
    );
  }
}
