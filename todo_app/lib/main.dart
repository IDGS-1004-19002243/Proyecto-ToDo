import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('tasks');
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'To-Do App', home: TodoPage());
  }
}

class TodoPage extends StatefulWidget {
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final Box box = Hive.box('tasks');

  void _showAddTaskDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final TextEditingController materiaController = TextEditingController();
    DateTime? selectedDateTime;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Agregar nueva tarea'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título de la tarea',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: materiaController,
                      decoration: const InputDecoration(labelText: 'Materia'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedDateTime == null
                                ? 'Selecciona fecha y hora de entrega'
                                : 'Entrega: ${selectedDateTime!.day}/${selectedDateTime!.month}/${selectedDateTime!.year} ${selectedDateTime!.hour}:${selectedDateTime!.minute}',
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.blue,
                          ),
                          child: const Text('Elegir'),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (date != null) {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null) {
                                setState(() {
                                  selectedDateTime = DateTime(
                                    date.year,
                                    date.month,
                                    date.day,
                                    time.hour,
                                    time.minute,
                                  );
                                });
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Guardar'),
                  onPressed: () {
                    final title = titleController.text.trim();
                    final desc = descController.text.trim();
                    final materia = materiaController.text.trim();
                    if (title.isNotEmpty &&
                        desc.isNotEmpty &&
                        materia.isNotEmpty &&
                        selectedDateTime != null) {
                      box.add({
                        'title': title,
                        'materia': materia,
                        'desc': desc,
                        'done': false,
                        'datetime': selectedDateTime!.toIso8601String(),
                      });
                      Navigator.of(context).pop();
                      setState(() {});
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditTaskDialog(int index) {
    final item = box.getAt(index);
    final TextEditingController titleController = TextEditingController(
      text: item['title'] ?? '',
    );
    final TextEditingController materiaController = TextEditingController(
      text: item['materia'] ?? '',
    );
    final TextEditingController descController = TextEditingController(
      text: item['desc'] ?? '',
    );
    DateTime? selectedDateTime = item['datetime'] != null
        ? DateTime.parse(item['datetime'])
        : null;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Editar tarea'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título de la tarea',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: materiaController,
                      decoration: const InputDecoration(labelText: 'Materia'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedDateTime == null
                                ? 'Selecciona fecha y hora de entrega'
                                : 'Entrega: ${selectedDateTime!.day}/${selectedDateTime!.month}/${selectedDateTime!.year} ${selectedDateTime!.hour}:${selectedDateTime!.minute}',
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.blue,
                          ),
                          child: const Text('Elegir'),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDateTime ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (date != null) {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: selectedDateTime != null
                                    ? TimeOfDay(
                                        hour: selectedDateTime!.hour,
                                        minute: selectedDateTime!.minute,
                                      )
                                    : TimeOfDay.now(),
                              );
                              if (time != null) {
                                setState(() {
                                  selectedDateTime = DateTime(
                                    date.year,
                                    date.month,
                                    date.day,
                                    time.hour,
                                    time.minute,
                                  );
                                });
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Guardar'),
                  onPressed: () {
                    final title = titleController.text.trim();
                    final materia = materiaController.text.trim();
                    final desc = descController.text.trim();
                    if (title.isNotEmpty &&
                        desc.isNotEmpty &&
                        materia.isNotEmpty &&
                        selectedDateTime != null) {
                      box.putAt(index, {
                        'title': title,
                        'materia': materia,
                        'desc': desc,
                        'done': item['done'],
                        'datetime': selectedDateTime!.toIso8601String(),
                      });
                      Navigator.of(context).pop();
                      setState(() {});
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _toggleTask(int index) {
    final item = box.getAt(index);
    box.putAt(index, {
      'title': item['title'],
      'desc': item['desc'],
      'done': !item['done'],
      'datetime': item['datetime'],
    });
    setState(() {});
  }

  void _deleteTask(int index) {
    box.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de tareas')),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No hay tareas registradas'));
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final item = box.getAt(index);
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(
                    item['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item['materia'] != null &&
                          item['materia'].toString().isNotEmpty)
                        Text('Materia: ${item['materia']}'),
                      if (item['desc'] != null &&
                          item['desc'].toString().isNotEmpty)
                        Text('Descripción: ${item['desc']}'),
                      if (item['datetime'] != null)
                        Text(
                          'Entrega: ' +
                              DateTime.parse(
                                item['datetime'],
                              ).toLocal().toString().substring(0, 16),
                        ),
                    ],
                  ),
                  leading: Checkbox(
                    value: item['done'],
                    onChanged: (_) => _toggleTask(index),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditTaskDialog(index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.blue),
                        onPressed: () => _deleteTask(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
        onPressed: _showAddTaskDialog,
        tooltip: 'Agregar tarea',
      ),
    );
  }
}
