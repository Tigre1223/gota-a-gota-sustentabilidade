import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const GotaAGotaApp());

class EcoTask {
  EcoTask({required this.title, this.done = false});

  final String title;
  bool done;

  // Prepara cada atitude para ser gravada como objeto JSON com o texto e a conclusão.
  Map<String, dynamic> toJson() => {'title': title, 'done': done};

  // Converte o objeto JSON lido do armazenamento de volta para uma atitude do app.
  factory EcoTask.fromJson(Map<String, dynamic> json) => EcoTask(
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}

class GotaAGotaApp extends StatelessWidget {
  const GotaAGotaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Gota a Gota',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F5B)),
          useMaterial3: true,
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _storageKey = 'eco_tasks_v1';
  final List<EcoTask> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Ao abrir a tela, lê a chave eco_tasks_v1 do armazenamento local. Se ela existir,
  // decodifica a lista JSON e recria cada EcoTask com seu texto e estado de conclusão;
  // se ainda não houver dados salvos, a lista permanece vazia. Só encerra o indicador
  // de carregamento enquanto a tela continua montada.
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved != null) {
      final decoded = jsonDecode(saved) as List<dynamic>;
      _tasks.addAll(decoded.map(
        (item) => EcoTask.fromJson(item as Map<String, dynamic>),
      ));
    }
    if (mounted) setState(() => _loading = false);
  }

  // Para salvar, transforma todas as atitudes atuais em mapas JSON, codifica a lista
  // completa como texto e grava esse texto na chave eco_tasks_v1 do shared_preferences.
  // A inclusão, a mudança de conclusão e a remoção chamam este método para que a lista
  // seja restaurada com o mesmo conteúdo na próxima abertura do aplicativo.
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_tasks.map((task) => task.toJson()).toList()),
    );
  }

  Future<void> _addTask(String title) async {
    if (title.trim().isEmpty) return;
    setState(() => _tasks.add(EcoTask(title: title.trim())));
    // Depois de incluir a atitude na lista em memória, grava a lista atualizada.
    await _saveTasks();
  }

  Future<void> _toggleTask(int index, bool? value) async {
    setState(() => _tasks[index].done = value ?? false);
    // Salva também o novo estado da caixa para manter a conclusão após reabrir o app.
    await _saveTasks();
  }

  Future<void> _removeTask(int index) async {
    setState(() => _tasks.removeAt(index));
    // Grava a lista sem o item removido para ele não reaparecer na próxima abertura.
    await _saveTasks();
  }

  Future<void> _confirmRemoveTask(int index) async {
    final task = _tasks[index];
    // Só remove e salva se a pessoa confirmar; cancelar mantém a lista como está.
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover atitude?'),
        content: Text('Deseja remover "${task.title}" da sua lista?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (shouldRemove == true && mounted) await _removeTask(index);
  }

  void _showAddDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nova atitude sustentável'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Ex.: levar minha garrafa reutilizável',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              _addTask(controller.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((task) => task.done).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gota a Gota'),
        actions: [
          IconButton(
            tooltip: 'Meu impacto',
            icon: const Icon(Icons.insights),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ImpactPage(tasks: _tasks)),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.eco, size: 36),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Pequenas escolhas, todos os dias.'),
                        ),
                        Text('$completed/${_tasks.length}'),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _tasks.isEmpty
                      ? const Center(
                          child: Text(
                              'Adicione sua primeira atitude sustentável.'),
                        )
                      : ListView.builder(
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            final task = _tasks[index];
                            return Dismissible(
                              key: ValueKey('${task.title}-$index'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _removeTask(index),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                color: Colors.red,
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              child: ListTile(
                                leading: Checkbox(
                                  value: task.done,
                                  onChanged: (value) =>
                                      _toggleTask(index, value),
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    decoration: task.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                trailing: IconButton(
                                  tooltip: 'Remover ${task.title}',
                                  icon: const Icon(Icons.delete_outline),
                                  color: Theme.of(context).colorScheme.error,
                                  onPressed: () => _confirmRemoveTask(index),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}

class ImpactPage extends StatelessWidget {
  const ImpactPage({super.key, required this.tasks});

  final List<EcoTask> tasks;

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.done).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Meu impacto')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.spa, size: 72, color: Color(0xFF087F5B)),
              const SizedBox(height: 16),
              Text(
                '${completed * 10} pontos verdes',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '$completed atitudes concluídas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              const Text(
                'Cada atitude concluída soma 10 pontos. Use esse contador '
                'como incentivo para manter seus hábitos sustentáveis.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
