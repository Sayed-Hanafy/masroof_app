import 'package:flutter_test/flutter_test.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_data_model.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_model.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_response_model.dart';
import 'package:masroof_app/features/transactions/data/repository/transaction_repository.dart';
import 'package:masroof_app/features/transactions/data/services/transaction_service.dart';
import 'package:masroof_app/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:masroof_app/features/auth/data/local/auth_local_data_source.dart';

class FakeAuthLocalDataSource implements AuthLocalDataSource {
  @override
  Future<String?> getToken() async {
    return 'test_token_123';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// Fake Repository لاختبار TransactionCubit دون الاتصال بالخادم
class FakeTransactionRepository extends TransactionRepository {
  FakeTransactionRepository()
    : super(
        transactionService: TransactionService(
          authLocalDataSource: FakeAuthLocalDataSource(),
        ),
      );

  TransactionResponseModel createResponse = TransactionResponseModel(
    status: true,
    message: 'Transaction added successfully',
    transactionId: 10,
  );

  TransactionResponseModel updateResponse = TransactionResponseModel(
    status: true,
    message: 'Transaction updated successfully',
    transactionId: 10,
  );

  TransactionResponseModel deleteResponse = TransactionResponseModel(
    status: true,
    message: 'Transaction deleted successfully',
    transactionId: 10,
  );

  bool throwCreateError = false;
  bool throwUpdateError = false;
  bool throwDeleteError = false;
  List<TransactionDataModel> transactionsResponse = [];

  bool throwGetError = false;

  @override
  Future<List<TransactionDataModel>> getTransactions() async {
    if (throwGetError) {
      throw Exception('Server error');
    }

    return List.from(transactionsResponse);
  }

  @override
  Future<TransactionResponseModel> createTransaction(
    TransactionModel transaction,
  ) async {
    if (throwCreateError) {
      throw Exception('Server error');
    }
    return createResponse;
  }

  @override
  Future<TransactionResponseModel> updateTransaction(
    int transactionId,
    TransactionModel transaction,
  ) async {
    if (throwUpdateError) {
      throw Exception('Server error');
    }
    return updateResponse;
  }

  @override
  Future<TransactionResponseModel> deleteTransaction(int transactionId) async {
    if (throwDeleteError) {
      throw Exception('Server error');
    }
    return deleteResponse;
  }
}

void main() {
  late FakeTransactionRepository fakeRepository;
  late TransactionCubit cubit;

  final transaction = TransactionModel(
    userId: 17,
    categoryId: 2,
    amount: 150.0,
    type: 'expense',
    description: 'Test transaction',
    transactionDate: DateTime(2026, 12, 1),
  );

  setUp(() {
    fakeRepository = FakeTransactionRepository();
    cubit = TransactionCubit(fakeRepository);
  });

  tearDown(() {
    cubit.close();
  });

  void prepareAnalysisData({
    required double currentExpense,
    required double previousExpense,
  }) {
    final transactions = <TransactionDataModel>[];

    if (currentExpense > 0) {
      transactions.add(
        TransactionDataModel(
          transactionId: 1,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: currentExpense,
          type: 'expense',
          description: 'Current month',
          transactionDate: '2026-12-10',
        ),
      );
    }

    if (previousExpense > 0) {
      transactions.add(
        TransactionDataModel(
          transactionId: 2,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: previousExpense,
          type: 'expense',
          description: 'Previous month',
          transactionDate: '2026-11-10',
        ),
      );
    }

    cubit.emit(
      cubit.state.copyWith(
        selectedAnalysisMonth: DateTime(2026, 12),
        transactions: transactions,
      ),
    );
  }

  group('TransactionCubit Create Tests', () {
    test('Create transaction succeeds', () async {
      await cubit.createTransaction(transaction);

      expect(cubit.state.status, EnTransactionStatus.success);
      expect(cubit.state.message, 'Transaction added successfully');
      expect(cubit.state.transactionId, 10);
    });

    test('Create transaction returns failure', () async {
      fakeRepository.createResponse = TransactionResponseModel(
        status: false,
        message: 'Failed to create transaction',
      );

      await cubit.createTransaction(transaction);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'Failed to create transaction');
    });

    test('Create transaction handles exception', () async {
      fakeRepository.throwCreateError = true;

      await cubit.createTransaction(transaction);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'حدث خطأ أثناء إضافة العملية');
    });
  });

  group('TransactionCubit Update Tests', () {
    test('Update transaction succeeds', () async {
      await cubit.updateTransaction(10, transaction);

      expect(cubit.state.status, EnTransactionStatus.success);
      expect(cubit.state.message, 'Transaction updated successfully');
      expect(cubit.state.transactionId, 10);
    });

    test('Update transaction returns failure', () async {
      fakeRepository.updateResponse = TransactionResponseModel(
        status: false,
        message: 'Failed to update transaction',
      );

      await cubit.updateTransaction(10, transaction);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'Failed to update transaction');
    });

    test('Update transaction handles exception', () async {
      fakeRepository.throwUpdateError = true;

      await cubit.updateTransaction(10, transaction);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'حدث خطأ أثناء تعديل العملية');
    });
  });

  group('TransactionCubit Delete Tests', () {
    test('Delete transaction succeeds', () async {
      await cubit.deleteTransaction(10);

      expect(cubit.state.status, EnTransactionStatus.success);
      expect(cubit.state.message, 'Transaction deleted successfully');
      expect(cubit.state.transactionId, 10);
    });

    test('Delete transaction returns failure', () async {
      fakeRepository.deleteResponse = TransactionResponseModel(
        status: false,
        message: 'Failed to delete transaction',
      );

      await cubit.deleteTransaction(10);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'Failed to delete transaction');
    });

    test('Delete transaction handles exception', () async {
      fakeRepository.throwDeleteError = true;

      await cubit.deleteTransaction(10);

      expect(cubit.state.status, EnTransactionStatus.failure);
      expect(cubit.state.message, 'حدث خطأ أثناء حذف العملية');
    });
  });

  group('TransactionCubit Get Transactions Tests', () {
    test('Get transactions succeeds and calculates totals', () async {
      fakeRepository.transactionsResponse = [
        TransactionDataModel(
          transactionId: 1,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: 100,
          type: 'expense',
          description: 'Food expense',
          transactionDate: '2026-12-01',
        ),
        TransactionDataModel(
          transactionId: 2,
          userId: 17,
          categoryId: 3,
          categoryName: 'Salary',
          amount: 1000,
          type: 'income',
          description: 'Monthly salary',
          transactionDate: '2026-12-02',
        ),
        TransactionDataModel(
          transactionId: 3,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: 200,
          type: 'expense',
          description: 'Another expense',
          transactionDate: '2026-11-30',
        ),
      ];

      await cubit.getTransaction();

      expect(cubit.state.getTransactionStatus, EnGetTransactionStatus.success);

      expect(cubit.state.transactions.length, 3);

      // التأكد من ترتيب العمليات من الأحدث إلى الأقدم
      expect(cubit.state.transactions[0].transactionId, 2);

      expect(cubit.state.transactions[1].transactionId, 1);

      expect(cubit.state.transactions[2].transactionId, 3);

      // التأكد من حساب الإجماليات
      expect(cubit.state.totalIncome, 1000);
      expect(cubit.state.totalExpense, 300);
      expect(cubit.state.balance, 700);
    });

    test('Get transactions handles empty list', () async {
      fakeRepository.transactionsResponse = [];

      await cubit.getTransaction();

      expect(cubit.state.getTransactionStatus, EnGetTransactionStatus.success);

      expect(cubit.state.transactions, isEmpty);
      expect(cubit.state.totalIncome, 0);
      expect(cubit.state.totalExpense, 0);
      expect(cubit.state.balance, 0);
    });

    test('Get transactions handles exception', () async {
      fakeRepository.throwGetError = true;

      await cubit.getTransaction();

      expect(cubit.state.getTransactionStatus, EnGetTransactionStatus.failure);

      expect(
        cubit.state.message,
        'تعذر تحديث العمليات. تحقق من اتصال الإنترنت وحاول مرة أخرى',
      );
    });
  });

  group('TransactionCubit Financial Analysis Tests', () {
    setUp(() {
      fakeRepository.transactionsResponse = [
        TransactionDataModel(
          transactionId: 1,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: 200,
          type: 'expense',
          description: 'Food expense',
          transactionDate: '2026-12-05',
        ),
        TransactionDataModel(
          transactionId: 2,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: 100,
          type: 'expense',
          description: 'Food expense',
          transactionDate: '2026-12-10',
        ),
        TransactionDataModel(
          transactionId: 3,
          userId: 17,
          categoryId: 3,
          categoryName: 'Transport',
          amount: 150,
          type: 'expense',
          description: 'Transport expense',
          transactionDate: '2026-12-12',
        ),
        TransactionDataModel(
          transactionId: 4,
          userId: 17,
          categoryId: 4,
          categoryName: 'Salary',
          amount: 2000,
          type: 'income',
          description: 'Salary',
          transactionDate: '2026-12-01',
        ),
        TransactionDataModel(
          transactionId: 5,
          userId: 17,
          categoryId: 2,
          categoryName: 'Food',
          amount: 250,
          type: 'expense',
          description: 'Previous month expense',
          transactionDate: '2026-11-15',
        ),
      ];

      // تحديد شهر التحليل ديسمبر 2026
      cubit.emit(
        cubit.state.copyWith(
          selectedAnalysisMonth: DateTime(2026, 12),
          transactions: fakeRepository.transactionsResponse,
        ),
      );
    });

    test('Get expenses by category succeeds', () {
      final result = cubit.getExpensesByCategory();

      expect(result['Food'], 300);
      expect(result['Transport'], 150);
      expect(result.length, 2);
    });

    test('Get total expenses for selected month succeeds', () {
      final result = cubit.getTotalExpensesForSelectedMonth();

      expect(result, 450);
    });

    test('Get total expenses for specific month succeeds', () {
      final result = cubit.getTotalExpensesForMonth(DateTime(2026, 11));

      expect(result, 250);
    });

    test('Get total income for selected month succeeds', () {
      final result = cubit.getTotalIncomeForSelectedMonth();

      expect(result, 2000);
    });

    test('Get balance for selected month succeeds', () {
      final result = cubit.getBalanceForSelectedMonth();

      expect(result, 1550);
    });

    test('Get expense change percentage succeeds', () {
      final result = cubit.getExpenseChangePercentage();

      // (450 - 250) / 250 * 100 = 80%
      expect(result, 80);
    });

    test('Is increase returns true when expenses increase', () {
      expect(cubit.isIncrease(), true);
    });
  });

  group('TransactionCubit Monthly Comparison Tests', () {
    test('Expense percentage returns zero when previous expenses are zero', () {
      prepareAnalysisData(currentExpense: 300, previousExpense: 0);

      expect(cubit.getExpenseChangePercentage(), 0);
    });

    test('Expense percentage calculates decrease correctly', () {
      prepareAnalysisData(currentExpense: 100, previousExpense: 200);

      expect(cubit.getExpenseChangePercentage(), -50);
    });

    test('Is increase returns false when expenses decrease', () {
      prepareAnalysisData(currentExpense: 100, previousExpense: 200);

      expect(cubit.isIncrease(), false);
    });

    test('Comparison message when both months have no expenses', () {
      prepareAnalysisData(currentExpense: 0, previousExpense: 0);

      expect(
        cubit.getExpenseComparisonMessage(),
        'لا توجد مصروفات في الشهرين للمقارنة',
      );
    });

    test('Comparison message when previous month has no expenses', () {
      prepareAnalysisData(currentExpense: 100, previousExpense: 0);

      expect(
        cubit.getExpenseComparisonMessage(),
        'لا توجد مصروفات في الشهر السابق للمقارنة',
      );
    });

    test('Comparison message when expenses increase', () {
      prepareAnalysisData(currentExpense: 300, previousExpense: 200);

      expect(cubit.getExpenseComparisonMessage(), 'زيادة عن الشهر السابق');
    });

    test('Comparison message when expenses decrease', () {
      prepareAnalysisData(currentExpense: 100, previousExpense: 200);

      expect(cubit.getExpenseComparisonMessage(), 'انخفاض عن الشهر السابق');
    });

    test('Comparison message when expenses do not change', () {
      prepareAnalysisData(currentExpense: 200, previousExpense: 200);

      expect(
        cubit.getExpenseComparisonMessage(),
        'لا يوجد تغيير عن الشهر السابق',
      );
    });
  });

  group('TransactionCubit Monthly Expenses Tests', () {
    test('Get monthly expenses calculates totals correctly', () {
      cubit.emit(
        cubit.state.copyWith(
          transactions: [
            TransactionDataModel(
              transactionId: 1,
              userId: 17,
              categoryId: 2,
              categoryName: 'Food',
              amount: 100,
              type: 'expense',
              description: 'Expense 1',
              transactionDate: '2026-12-05',
            ),
            TransactionDataModel(
              transactionId: 2,
              userId: 17,
              categoryId: 3,
              categoryName: 'Transport',
              amount: 200,
              type: 'expense',
              description: 'Expense 2',
              transactionDate: '2026-12-15',
            ),
            TransactionDataModel(
              transactionId: 3,
              userId: 17,
              categoryId: 4,
              categoryName: 'Salary',
              amount: 1000,
              type: 'income',
              description: 'Income',
              transactionDate: '2026-12-01',
            ),
            TransactionDataModel(
              transactionId: 4,
              userId: 17,
              categoryId: 2,
              categoryName: 'Food',
              amount: 150,
              type: 'expense',
              description: 'Previous month',
              transactionDate: '2026-11-20',
            ),
          ],
        ),
      );

      final result = cubit.getMonthlyExpenses();

      expect(result[DateTime(2026, 12)], 300);
      expect(result[DateTime(2026, 11)], 150);
      expect(result.length, 2);
    });

    test('Get last six months expenses returns six months', () {
      prepareAnalysisData(currentExpense: 300, previousExpense: 200);

      final result = cubit.getLastSixMonthsExpenses();

      expect(result.length, 6);

      expect(result[DateTime(2026, 7)], 0);
      expect(result[DateTime(2026, 8)], 0);
      expect(result[DateTime(2026, 9)], 0);
      expect(result[DateTime(2026, 10)], 0);
      expect(result[DateTime(2026, 11)], 200);
      expect(result[DateTime(2026, 12)], 300);
    });
  });

  group('TransactionCubit Analysis Month Navigation Tests', () {
    test('Previous analysis month works correctly', () {
      cubit.emit(
        cubit.state.copyWith(selectedAnalysisMonth: DateTime(2027, 1)),
      );

      cubit.previousAnalysisMonth();

      expect(cubit.state.selectedAnalysisMonth, DateTime(2026, 12));
    });

    test('Next analysis month moves to current month', () {
      final now = DateTime.now();
      final previousMonth = DateTime(now.year, now.month - 1);

      cubit.emit(cubit.state.copyWith(selectedAnalysisMonth: previousMonth));

      cubit.nextAnalysisMonth();

      expect(cubit.state.selectedAnalysisMonth, DateTime(now.year, now.month));
    });

    test('Next analysis month cannot exceed current month', () {
      final now = DateTime.now();

      cubit.emit(
        cubit.state.copyWith(
          selectedAnalysisMonth: DateTime(now.year, now.month),
        ),
      );

      cubit.nextAnalysisMonth();

      expect(cubit.state.selectedAnalysisMonth, DateTime(now.year, now.month));
    });
  });

  group('TransactionCubit Reset Tests', () {
    test('Reset transaction status clears message and transaction ID', () {
      cubit.emit(
        cubit.state.copyWith(
          status: EnTransactionStatus.success,
          message: 'Transaction completed',
          transactionId: 10,
          selectedType: 'expense',
          selectedDate: DateTime(2026, 12, 1),
        ),
      );

      cubit.resetTransactionStatus();

      expect(cubit.state.status, EnTransactionStatus.initial);
      expect(cubit.state.message, isNull);
      expect(cubit.state.transactionId, isNull);

      // لا يمسح نوع العملية أو التاريخ
      expect(cubit.state.selectedType, 'expense');
      expect(cubit.state.selectedDate, DateTime(2026, 12, 1));
    });

    test('Reset transaction form clears all form selections', () {
      cubit.emit(
        cubit.state.copyWith(
          status: EnTransactionStatus.success,
          message: 'Transaction completed',
          transactionId: 10,
          selectedType: 'expense',
          selectedDate: DateTime(2026, 12, 1),
        ),
      );

      cubit.resetTransactionForm();

      expect(cubit.state.status, EnTransactionStatus.initial);
      expect(cubit.state.message, isNull);
      expect(cubit.state.transactionId, isNull);
      expect(cubit.state.selectedType, isNull);
      expect(cubit.state.selectedDate, isNull);
    });
  });
}
