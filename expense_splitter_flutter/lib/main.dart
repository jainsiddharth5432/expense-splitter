import 'package:expense_splitter_client/expense_splitter_client.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

late final Client client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final serverUrl = await getServerUrl();
  client = Client(serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Splitter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      home: const GroupsPage(),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirmDelete(BuildContext context, String what) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete this?'),
      content: Text('"$what" will be deleted permanently.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('No'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Yes, delete'),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Keeps the content in a neat centred column on wide screens.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.controller});

  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    );
  }
}

/// First screen: list of groups and a form to create one.
class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  final _name = TextEditingController();
  final _members = TextEditingController();
  final _scroll = ScrollController();
  List<ExpenseGroup> _groups = [];
  ExpenseGroup? _editing;

  void _startEdit(ExpenseGroup group) {
    setState(() => _editing = group);
    _name.text = group.name;
    _members.text = group.members.join(', ');
    _scroll.jumpTo(0);
  }

  void _cancelEdit() {
    setState(() => _editing = null);
    _name.clear();
    _members.clear();
  }

  Future<void> _delete(ExpenseGroup group) async {
    if (!await confirmDelete(context, group.name)) return;
    try {
      await client.expense.deleteGroup(group.id!);
      if (_editing?.id == group.id) _cancelEdit();
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final groups = await client.expense.getGroups();
      if (mounted) setState(() => _groups = groups);
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    final members = _members.text
        .split(',')
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList();
    if (name.isEmpty || members.length < 2) {
      showMessage(context, 'Enter a group name and at least 2 members');
      return;
    }
    final editing = _editing;
    try {
      if (editing == null) {
        await client.expense.createGroup(
          ExpenseGroup(name: name, members: members),
        );
      } else {
        // Members who already appear in an expense cannot be removed.
        final expenses = await client.expense.getExpenses(editing.id!);
        final used = {
          for (final e in expenses) ...[e.paidBy, ...e.splitBetween],
        };
        final missing = used.difference(members.toSet());
        if (missing.isNotEmpty) {
          if (mounted) {
            showMessage(
              context,
              'Delete expenses involving ${missing.join(', ')} first',
            );
          }
          return;
        }
        await client.expense.updateGroup(
          editing.copyWith(name: name, members: members),
        );
      }
      _cancelEdit();
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💸 Expense Splitter'),
        centerTitle: true,
      ),
      body: PageBody(
        controller: _scroll,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Group name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _members,
            decoration: const InputDecoration(
              labelText: 'Members (separate with commas)',
              hintText: 'Aman, Riya, Jain',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _create,
            icon: Icon(_editing == null ? Icons.group_add : Icons.save),
            label: Text(_editing == null ? 'Create group' : 'Update group'),
          ),
          if (_editing != null)
            TextButton(onPressed: _cancelEdit, child: const Text('Cancel')),
          const SizedBox(height: 24),
          if (_groups.isEmpty)
            const Center(child: Text('No groups yet. Create one above 👆')),
          for (final group in _groups)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(group.name.characters.first.toUpperCase()),
                ),
                title: Text(group.name),
                subtitle: Text(group.members.join(', ')),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit),
                      onPressed: () => _startEdit(group),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(group),
                    ),
                  ],
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GroupPage(group: group)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Second screen: add expenses and see who pays whom.
class GroupPage extends StatefulWidget {
  const GroupPage({super.key, required this.group});

  final ExpenseGroup group;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  late String _paidBy = widget.group.members.first;
  late final Set<String> _splitBetween = widget.group.members.toSet();
  List<Expense> _expenses = [];
  List<String> _settlements = [];
  bool _saving = false;
  final _scroll = ScrollController();
  Expense? _editing;

  void _startEdit(Expense expense) {
    setState(() {
      _editing = expense;
      _paidBy = expense.paidBy;
      _splitBetween
        ..clear()
        ..addAll(expense.splitBetween);
    });
    _title.text = expense.title;
    _amount.text = (expense.amountPaise / 100).toStringAsFixed(2);
    _scroll.jumpTo(0);
  }

  void _cancelEdit() {
    setState(() {
      _editing = null;
      _splitBetween.addAll(widget.group.members);
    });
    _title.clear();
    _amount.clear();
  }

  Future<void> _delete(Expense expense) async {
    if (!await confirmDelete(context, expense.title)) return;
    try {
      await client.expense.deleteExpense(expense.id!);
      if (_editing?.id == expense.id) _cancelEdit();
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final id = widget.group.id!;
      final expenses = await client.expense.getExpenses(id);
      final settlements = await client.expense.settleUp(id);
      if (!mounted) return;
      setState(() {
        _expenses = expenses;
        _settlements = settlements;
      });
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  Future<void> _add() async {
    final title = _title.text.trim();
    final rupees = double.tryParse(_amount.text.trim());
    if (title.isEmpty ||
        rupees == null ||
        !rupees.isFinite ||
        rupees < 0.01 ||
        _splitBetween.isEmpty) {
      showMessage(context, 'Enter a title, a valid amount and select members');
      return;
    }
    setState(() => _saving = true);
    final expense = Expense(
      id: _editing?.id,
      groupId: widget.group.id!,
      title: title,
      amountPaise: (rupees * 100).round(),
      paidBy: _paidBy,
      splitBetween: _splitBetween.toList(),
    );
    try {
      if (_editing == null) {
        await client.expense.addExpense(expense);
      } else {
        await client.expense.updateExpense(expense);
      }
      _cancelEdit();
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name), centerTitle: true),
      body: PageBody(
        controller: _scroll,
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('Total spent'),
                  Text(
                    'Rs ${(_expenses.fold<int>(0, (sum, e) => sum + e.amountPaise) / 100).toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'What was it for?'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount (Rs)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('$_paidBy-${_editing?.id}'),
            initialValue: _paidBy,
            decoration: const InputDecoration(labelText: 'Paid by'),
            items: [
              for (final m in widget.group.members)
                DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (value) => setState(() => _paidBy = value!),
          ),
          const SizedBox(height: 12),
          const Text('Split between'),
          Wrap(
            spacing: 8,
            children: [
              for (final m in widget.group.members)
                FilterChip(
                  label: Text(m),
                  selected: _splitBetween.contains(m),
                  onSelected: (on) => setState(
                    () => on ? _splitBetween.add(m) : _splitBetween.remove(m),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _add,
            child: Text(
              _editing == null ? 'Add expense' : 'Update expense',
            ),
          ),
          if (_editing != null)
            TextButton(onPressed: _cancelEdit, child: const Text('Cancel')),
          const Divider(height: 32),
          Text('Who pays whom', style: heading),
          if (_settlements.isEmpty) const Text('All settled up ✅'),
          for (final line in _settlements)
            Card(
              child: ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(line),
              ),
            ),
          const SizedBox(height: 16),
          Text('All expenses', style: heading),
          for (final e in _expenses)
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(e.title),
                subtitle: Text('Paid by ${e.paidBy}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rs ${(e.amountPaise / 100).toStringAsFixed(2)}',
                      style: heading,
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit),
                      onPressed: () => _startEdit(e),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(e),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
