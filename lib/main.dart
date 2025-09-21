import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const ExpenseTrackerPage(),
    );
  }
}
class ExpenseTrackerPage extends StatefulWidget {
  const ExpenseTrackerPage({super.key});

  @override
  State<ExpenseTrackerPage> createState() => _ExpenseTrackerPageState();
}

class _ExpenseTrackerPageState extends State<ExpenseTrackerPage> {
  double totalBalance = 0;
  double weeklyExpense = 0;

  List<Map<String, dynamic>> expenses = [];
  List<double> weeklyData = List.filled(7, 0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> expensesJson = expenses.map((e) {
      return jsonEncode({
        "name": e["name"],
        "amount": e["amount"],
        "date": (e["date"] as DateTime).toIso8601String(),
      });
    }).toList();

    await prefs.setStringList("expenses", expensesJson);
    await prefs.setDouble("balance", totalBalance);
  }
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    double savedBalance = prefs.getDouble("balance") ?? 0;
    List<String>? expensesJson = prefs.getStringList("expenses");

    List<Map<String, dynamic>> loadedExpenses = [];

    if (expensesJson != null) {
      loadedExpenses = expensesJson.map((e) {
        final map = jsonDecode(e);
        return {
          "icon": Icons.shopping_cart,
          "name": map["name"],
          "amount": map["amount"],
          "date": DateTime.parse(map["date"]),
        };
      }).toList();
    }

    List<double> newWeeklyData = List.filled(7, 0);
    double newWeeklyExpense = 0;

    for (var item in loadedExpenses) {
      int weekday = (item["date"] as DateTime).weekday - 1;
      newWeeklyExpense += item["amount"];
      newWeeklyData[weekday] += item["amount"];
    }

    setState(() {
      totalBalance = savedBalance;
      expenses = loadedExpenses;
      weeklyExpense = newWeeklyExpense;
      weeklyData = newWeeklyData;
    });
  }
  void _addExpense() {
    String name = "";
    double amount = 0;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Expense"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: "Expense Name"),
                onChanged: (value) => name = value,
              ),
              TextField(
                decoration: const InputDecoration(labelText: "Amount"),
                keyboardType: TextInputType.number,
                onChanged: (value) => amount = double.tryParse(value) ?? 0,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Add"),
              onPressed: () {
                if (name.isNotEmpty && amount > 0) {
                  setState(() {
                    int weekday = DateTime.now().weekday - 1;

                    expenses.add({
                      "icon": Icons.shopping_cart,
                      "name": name,
                      "amount": amount,
                      "date": DateTime.now(),
                    });

                    weeklyExpense += amount;
                    totalBalance -= amount;
                    weeklyData[weekday] += amount;
                  });
                  _saveData();
                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }
  void _addIncome() {
    double income = 0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Income"),
          content: TextField(
            decoration: const InputDecoration(labelText: "Amount"),
            keyboardType: TextInputType.number,
            onChanged: (value) => income = double.tryParse(value) ?? 0,
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Add"),
              onPressed: () {
                if (income > 0) {
                  setState(() {
                    totalBalance += income;
                  });
                  _saveData();
                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }
  void _deleteExpense(int index) {
    setState(() {
      var item = expenses[index];
      int weekday = (item["date"] as DateTime).weekday - 1;

      weeklyExpense -= item["amount"];
      totalBalance += item["amount"];
      weeklyData[weekday] -= item["amount"];

      expenses.removeAt(index);
    });
    _saveData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Expense Tracker",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_card, color: Colors.teal),
            tooltip: "Add Income",
            onPressed: _addIncome,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Colors.teal.shade100,
              child: const Icon(Icons.account_balance_wallet, color: Colors.teal),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Total Balance",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹$totalBalance",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "This Week Expense",
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹$weeklyExpense",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 150,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = [
                                  "Mon",
                                  "Tue",
                                  "Wed",
                                  "Thu",
                                  "Fri",
                                  "Sat",
                                  "Sun"
                                ];
                                return Text(days[value.toInt()]);
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(show: false),
                        barGroups: [
                          for (int i = 0; i < 7; i++)
                            BarChartGroupData(x: i, barRods: [
                              BarChartRodData(
                                toY: weeklyData[i],
                                color: Colors.teal,
                              )
                            ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Expanded(
              child: expenses.isEmpty
                  ? const Center(child: Text("No expenses yet"))
                  : ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  var item = expenses[index];
                  String dateStr =
                  DateFormat("EEE, d MMM").format(item["date"]);
                  return Dismissible(
                    key: ValueKey(item["date"]), // Fix for auto remove
                    direction: DismissDirection.endToStart,
                    onDismissed: (direction) => _deleteExpense(index),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child:
                      const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.shade200,
                        child: Icon(item["icon"], color: Colors.teal),
                      ),
                      title: Text(item["name"]),
                      subtitle: Text(dateStr),
                      trailing: Text(
                        "₹${item["amount"]}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
