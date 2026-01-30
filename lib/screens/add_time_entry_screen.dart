import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

class AddTimeEntryScreen extends StatefulWidget {
  @override
  _AddTimeEntryScreenState createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProjectId;
  String? _selectedTaskId;
  double _totalTime = 0.0;
  DateTime _selectedDate = DateTime.now();
  String _notes = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Time Entry'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          // Check if projects and tasks exist
          if (provider.projects.isEmpty || provider.tasks.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
                    SizedBox(height: 16),
                    Text(
                      'Setup Required',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      provider.projects.isEmpty && provider.tasks.isEmpty
                          ? 'Please add projects and tasks first'
                          : provider.projects.isEmpty
                              ? 'Please add projects first'
                              : 'Please add tasks first',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: Icon(Icons.arrow_back),
                      label: Text('Go Back'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  DropdownButtonFormField<String>(
                    value: _selectedProjectId,
                    decoration: InputDecoration(
                      labelText: 'Project',
                      border: OutlineInputBorder(),
                    ),
                    hint: Text('Select a project'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a project';
                      }
                      return null;
                    },
                    items: provider.projects.isEmpty
                        ? null
                        : provider.projects.map((project) {
                            return DropdownMenuItem<String>(
                              value: project.id,
                              child: Text(project.name),
                            );
                          }).toList(),
                    onChanged: provider.projects.isEmpty
                        ? null
                        : (String? newValue) {
                            setState(() {
                              _selectedProjectId = newValue;
                            });
                          },
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedTaskId,
                    decoration: InputDecoration(
                      labelText: 'Task',
                      border: OutlineInputBorder(),
                    ),
                    hint: Text('Select a task'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a task';
                      }
                      return null;
                    },
                    items: provider.tasks.isEmpty
                        ? null
                        : provider.tasks.map((task) {
                            return DropdownMenuItem<String>(
                              value: task.id,
                              child: Text(task.name),
                            );
                          }).toList(),
                    onChanged: provider.tasks.isEmpty
                        ? null
                        : (String? newValue) {
                            setState(() {
                              _selectedTaskId = newValue;
                            });
                          },
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Total Time (hours)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter total time';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                    onSaved: (value) => _totalTime = double.parse(value!),
                  ),
                  SizedBox(height: 16),
                  ListTile(
                    title: Text('Date'),
                    subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                    trailing: Icon(Icons.calendar_today),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                      side: BorderSide(color: Colors.grey),
                    ),
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null && picked != _selectedDate) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter some notes';
                      }
                      return null;
                    },
                    onSaved: (value) => _notes = value!,
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        Provider.of<TimeEntryProvider>(context, listen: false)
                            .addTimeEntry(TimeEntry(
                          id: DateTime.now().toString(),
                          projectId: _selectedProjectId!,
                          taskId: _selectedTaskId!,
                          totalTime: _totalTime,
                          date: _selectedDate,
                          notes: _notes,
                        ));
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Time entry added')),
                        );
                      }
                    },
                    child: Text('Save', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}