import 'models/category.dart';
import 'models/transaction.dart';


// Ito yung mga default categories na makikita sa app kapag first time user.
const defaultCategories = <Category>[
  // Expenses
  Category(id: 'food', name: 'Food', icon: 'restaurant', color: '#00C27A', type: TransactionType.expense, isDefault: true),
  Category(id: 'transport', name: 'Transport', icon: 'directions_bus', color: '#F79009', type: TransactionType.expense, isDefault: true),
  Category(id: 'load_internet', name: 'Load/Internet', icon: 'wifi', color: '#5925DC', type: TransactionType.expense, isDefault: true),
  Category(id: 'school', name: 'School', icon: 'school', color: '#1570EF', type: TransactionType.expense, isDefault: true),
  Category(id: 'bills', name: 'Bills', icon: 'receipt_long', color: '#B54708', type: TransactionType.expense, isDefault: true),
  Category(id: 'shopping', name: 'Shopping', icon: 'shopping_bag', color: '#DD2590', type: TransactionType.expense, isDefault: true),
  Category(id: 'health', name: 'Health', icon: 'favorite', color: '#D92D20', type: TransactionType.expense, isDefault: true),
  Category(id: 'others', name: 'Others', icon: 'more_horiz', color: '#4B5565', type: TransactionType.expense, isDefault: true),

  // Income
  Category(id: 'salary', name: 'Salary', icon: 'payments', color: '#067647', type: TransactionType.income, isDefault: true),
  Category(id: 'allowance', name: 'Allowance', icon: 'account_balance_wallet', color: '#0A3D28', type: TransactionType.income, isDefault: true),
  Category(id: 'other_income', name: 'Other income', icon: 'add_circle', color: '#0E9384', type: TransactionType.income, isDefault: true),
];
