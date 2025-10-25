import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kwentoko_app/new_entry_screen.dart';
import 'package:kwentoko_app/screens/entry_detail_screen.dart';
import 'package:table_calendar/table_calendar.dart';

class EntriesScreen extends StatefulWidget {
  const EntriesScreen({Key? key}) : super(key: key);

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  bool showListView = true;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<QueryDocumentSnapshot>> _groupedEntries = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7EF),
      appBar: AppBar(
        title: const Text('My Stories'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12.0, bottom: 6),
            child: Center(
              child: ToggleButtons(
                borderRadius: BorderRadius.circular(8),
                selectedColor: Colors.white,
                fillColor: Colors.teal,
                color: Colors.black,
                constraints: const BoxConstraints(minHeight: 36, minWidth: 110),
                isSelected: [showListView, !showListView],
                onPressed: (index) {
                  setState(() {
                    showListView = index == 0;
                  });
                },
                children: const [
                  Text('List View'),
                  Text('Calendar View'),
                ],
              ),
            ),
          ),

          // Main Body with Firestore Stream
          Expanded(
            child: currentUser == null
                ? const Center(child: Text('User not logged in.'))
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser!.uid)
                        .collection('entries')
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text('No entries found.'));
                      }

                      final entries = snapshot.data!.docs;

                      if (showListView) {
                        return ListView.builder(
                          itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            final entryDate = (entry['timestamp'] as Timestamp).toDate();
                            final formattedDate =
                                DateFormat('MMMM d, yyyy • h:mm a').format(entryDate);
                            final isFavorite = entry['isFavorite'] ?? false;

                            return _buildDismissibleCard(entry, formattedDate, isFavorite);
                          },
                        );
                      } else {
                        _groupedEntries = _groupEntriesByDay(entries);

                        final selectedEntries =
                            _getEventsForDay(_selectedDay ?? _focusedDay);

                        return SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                TableCalendar(
                                  focusedDay: _focusedDay,
                                  firstDay: DateTime.utc(2000, 1, 1),
                                  lastDay: DateTime.utc(2100, 12, 31),
                                  selectedDayPredicate: (day) =>
                                      isSameDay(_selectedDay, day),
                                  onDaySelected: (selectedDay, focusedDay) {
                                    setState(() {
                                      _selectedDay = selectedDay;
                                      _focusedDay = focusedDay;
                                    });
                                  },
                                  eventLoader: (day) {
                                    return _groupedEntries[
                                            DateTime(day.year, day.month, day.day)] ??
                                        [];
                                  },
                                  calendarStyle: const CalendarStyle(
                                    todayDecoration: BoxDecoration(
                                      color: Colors.blueAccent,
                                      shape: BoxShape.circle,
                                    ),
                                    selectedDecoration: BoxDecoration(
                                      color: Colors.deepPurple,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  headerStyle: const HeaderStyle(
                                    formatButtonVisible: false,
                                    titleCentered: true,
                                  ),
                                  daysOfWeekHeight: 24,
                                  rowHeight: 38,
                                ),
                                const SizedBox(height: 8),
                                selectedEntries.isEmpty
                                    ? const Padding(
                                        padding: EdgeInsets.only(top: 20),
                                        child: Center(
                                          child: Text('No entries for this date.'),
                                        ),
                                      )
                                    : Column(
                                        children: selectedEntries.map((entry) {
                                          final entryDate =
                                              (entry['timestamp'] as Timestamp)
                                                  .toDate();
                                          final formattedDate = DateFormat(
                                                  'MMMM d, yyyy • h:mm a')
                                              .format(entryDate);
                                          final isFavorite =
                                              entry['isFavorite'] ?? false;

                                          return _buildDismissibleCard(
                                              entry, formattedDate, isFavorite);
                                        }).toList(),
                                      ),
                              ],
                            ),
                          ),
                        );
                      }
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => NewEntryScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Group entries by date
  Map<DateTime, List<QueryDocumentSnapshot>> _groupEntriesByDay(
      List<QueryDocumentSnapshot> entries) {
    Map<DateTime, List<QueryDocumentSnapshot>> map = {};
    for (var entry in entries) {
      final date = (entry['timestamp'] as Timestamp).toDate();
      final day = DateTime(date.year, date.month, date.day);
      if (!map.containsKey(day)) {
        map[day] = [];
      }
      map[day]!.add(entry);
    }
    return map;
  }

  // Get entries for selected day
  List<QueryDocumentSnapshot> _getEventsForDay(DateTime day) {
    return _groupedEntries[DateTime(day.year, day.month, day.day)] ?? [];
  }

  // Entry Card
  Widget _buildEntryCard(
      QueryDocumentSnapshot entry, String formattedDate, bool isFavorite) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        title: Text(entry['title'] ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: isFavorite ? Colors.amber : Colors.grey,
          ),
          onPressed: () {
            entry.reference.update({'isFavorite': !isFavorite});
          },
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EntryDetailsScreen(
                entryId: entry.id,
                userId: currentUser!.uid,
              ),
            ),
          );
        },
      ),
    );
  }

  // Dismissible Entry Card
  Widget _buildDismissibleCard(
      QueryDocumentSnapshot entry, String formattedDate, bool isFavorite) {
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: const Text('Are you sure you want to delete this entry?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Delete')),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        await entry.reference.delete();
        setState(() {}); // Refresh UI
      },
      child: _buildEntryCard(entry, formattedDate, isFavorite),
    );
  }
}