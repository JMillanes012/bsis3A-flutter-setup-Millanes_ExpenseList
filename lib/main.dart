import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const ExpensesHomePage(),
    );
  }
}

//////////////////////////////////////////////////////
// EXPENSE MODEL
//////////////////////////////////////////////////////

class Expense {
  String title;
  double amount;
  String date;

  Expense({
    required this.title,
    required this.amount,
    required this.date,
  });
}

//////////////////////////////////////////////////////
// EXPENSE ITEM WIDGET
//////////////////////////////////////////////////////

class ExpenseItem extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ExpenseItem({
    super.key,
    required this.expense,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          child: Icon(Icons.attach_money),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(expense.date),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            Text(
              "₱${expense.amount.toStringAsFixed(2)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 10),

            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),

          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// HOME PAGE
//////////////////////////////////////////////////////

class ExpensesHomePage extends StatefulWidget {
  const ExpensesHomePage({super.key});

  @override
  State<ExpensesHomePage> createState() => _ExpensesHomePageState();
}

class _ExpensesHomePageState extends State<ExpensesHomePage> {

  final List<Expense> _expenses = [
    Expense(title: "Food", amount: 150, date: "Mar 10"),
    Expense(title: "Transportation", amount: 60, date: "Mar 11"),
    Expense(title: "Snacks", amount: 45, date: "Mar 12"),
    Expense(title: "Groceries", amount: 320, date: "Mar 13"),
    Expense(title: "Coffee", amount: 120, date: "Mar 14"),
  ];

  double get totalAmount {
    return _expenses.fold(0, (sum, item) => sum + item.amount);
  }

  //////////////////////////////////////////////////////
  // EDIT EXPENSE
  //////////////////////////////////////////////////////

  void _editExpense(int index) async {
    final updatedExpense = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditExpensePage(expense: _expenses[index]),
      ),
    );

    if (updatedExpense != null) {
      setState(() {
        _expenses[index] = updatedExpense;
      });
    }
  }

  //////////////////////////////////////////////////////
  // DELETE EXPENSE
  //////////////////////////////////////////////////////

  void _deleteExpense(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Expense"),
        content: const Text("Are you sure you want to delete this expense?"),
        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text("Cancel"),
          ),

          TextButton(
            onPressed: () {
              setState(() {
                _expenses.removeAt(index);
              });
              Navigator.pop(ctx);
            },
            child: const Text("Delete"),
          ),

        ],
      ),
    );
  }

  //////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [

          //////////////////////////////////////////////////////
          // TOTAL CARD
          //////////////////////////////////////////////////////

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  "Total Expenses",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Text(
                  "₱${totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////////
          // LIST OR EMPTY STATE
          //////////////////////////////////////////////////////

          Expanded(
            child: _expenses.isEmpty
                ? const EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _expenses.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return ExpenseItem(
                        expense: _expenses[index],
                        onTap: () {
                          _editExpense(index);
                        },
                        onDelete: () {
                          _deleteExpense(index);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////
// EDIT EXPENSE PAGE
//////////////////////////////////////////////////////

class EditExpensePage extends StatefulWidget {
  final Expense expense;

  const EditExpensePage({super.key, required this.expense});

  @override
  State<EditExpensePage> createState() => _EditExpensePageState();
}

class _EditExpensePageState extends State<EditExpensePage> {

  late TextEditingController titleController;
  late TextEditingController amountController;
  late TextEditingController dateController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.expense.title);
    amountController =
        TextEditingController(text: widget.expense.amount.toString());
    dateController = TextEditingController(text: widget.expense.date);
  }

  void _save() {
    final updatedExpense = Expense(
      title: titleController.text,
      amount: double.tryParse(amountController.text) ?? 0,
      date: dateController.text,
    );

    Navigator.pop(context, updatedExpense);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Expense"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: "Date"),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: _save,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// EMPTY STATE
//////////////////////////////////////////////////////

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [

          Icon(
            Icons.receipt_long,
            size: 80,
            color: Colors.grey,
          ),

          SizedBox(height: 16),

          Text(
            "No expenses yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Text(
            "Tap + to add one",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}