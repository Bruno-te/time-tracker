import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/time_entry_provider.dart';
import 'add_time_entry_screen.dart';
import 'project_management_screen.dart';
import 'task_management_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Time Tracker'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            tabs: [
              Tab(text: 'Entries'),
              Tab(text: 'Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Colors.green,
                ),
                child: Text(
                  'Time Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.folder),
                title: Text('Projects'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProjectManagementScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.task),
                title: Text('Tasks'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskManagementScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildEntriesList(),
            _buildProjectsGroupedList(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddTimeEntryScreen()),
            );
          },
          backgroundColor: Colors.green,
          child: Icon(Icons.add, color: Colors.white),
          tooltip: 'Add Time Entry',
        ),
      ),
    );
  }

  Widget _buildEntriesList() {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return Center(
            child: Text(
              'No time entries yet.\nTap + to add one!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: provider.entries.length,
          itemBuilder: (context, index) {
            final entry = provider.entries[index];
            return Dismissible(
              key: Key(entry.id),
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(right: 20),
                child: Icon(Icons.delete, color: Colors.white),
              ),
              direction: DismissDirection.endToStart,
              onDismissed: (direction) {
                provider.deleteTimeEntry(entry.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Entry deleted')),
                );
              },
              child: Card(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(
                    '${provider.getProjectName(entry.projectId)} - ${entry.totalTime} hours',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Task: ${provider.getTaskName(entry.taskId)}'),
                      Text('Date: ${DateFormat('yyyy-MM-dd').format(entry.date)}'),
                      if (entry.notes.isNotEmpty)
                        Text('Notes: ${entry.notes}'),
                    ],
                  ),
                  trailing: Icon(Icons.chevron_right),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProjectsGroupedList() {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        final groupedEntries = provider.getEntriesGroupedByProject();

        if (groupedEntries.isEmpty) {
          return Center(
            child: Text(
              'No time entries yet.\nTap + to add one!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView(
          children: groupedEntries.entries.map((mapEntry) {
            final projectId = mapEntry.key;
            final entries = mapEntry.value;
            final totalTime = provider.getTotalTimeForProject(projectId);

            return Card(
              margin: EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text(
                  provider.getProjectName(projectId),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Total: $totalTime hours'),
                children: entries.map((entry) {
                  return ListTile(
                    title: Text('${provider.getTaskName(entry.taskId)} - ${entry.totalTime} hours'),
                    subtitle: Text(DateFormat('yyyy-MM-dd').format(entry.date)),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}