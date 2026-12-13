import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_data_model.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_model.dart';
import 'package:masroof_app/features/transactions/data/repository/transaction_repository.dart';
import 'package:masroof_app/core/errors/session_expired_exception.dart';
part 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository transactionRepository;
  final Future<void> Function()? onSessionExpired;

  TransactionCubit(this.transactionRepository, {this.onSessionExpired})
    : super(TransactionState(selectedAnalysisMonth: DateTime.now()));

  void selectTransactionType(String type) {
    emit(state.copyWith(selectedType: type));
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  Future<void> createTransaction(TransactionModel transaction) async {
    emit(
      state.copyWith(status: EnTransactionStatus.loading, clearMessage: true),
    );

    try {
      final response = await transactionRepository.createTransaction(
        transaction,
      );
      if (isClosed) return;

      if (response.status) {
        emit(
          state.copyWith(
            status: EnTransactionStatus.success,
            message: response.message,
            transactionId: response.transactionId,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnTransactionStatus.failure,
            message: response.message,
          ),
        );
      }
    } on SessionExpiredException catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(status: EnTransactionStatus.failure, message: e.message),
      );

      await onSessionExpired?.call();
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: EnTransactionStatus.failure,
          message: 'حدث خطأ أثناء إضافة العملية',
        ),
      );
    }
  }

  Future<void> updateTransaction(
    int transactionId,
    TransactionModel transaction,
  ) async {
    emit(
      state.copyWith(
        status: EnTransactionStatus.loading,
        clearMessage: true,
        clearTransactionId: true,
      ),
    );

    try {
      final response = await transactionRepository.updateTransaction(
        transactionId,
        transaction,
      );
      if (isClosed) return;

      if (response.status) {
        emit(
          state.copyWith(
            status: EnTransactionStatus.success,
            message: response.message,
            transactionId: response.transactionId,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnTransactionStatus.failure,
            message: response.message,
          ),
        );
      }
    } on SessionExpiredException catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(status: EnTransactionStatus.failure, message: e.message),
      );

      await onSessionExpired?.call();
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: EnTransactionStatus.failure,
          message: 'حدث خطأ أثناء تعديل العملية',
        ),
      );
    }
  }

  Future<void> deleteTransaction(int transactionId) async {
    emit(
      state.copyWith(
        status: EnTransactionStatus.loading,
        clearMessage: true,
        clearTransactionId: true,
      ),
    );

    try {
      final response = await transactionRepository.deleteTransaction(
        transactionId,
      );
      if (isClosed) return;

      if (response.status) {
        emit(
          state.copyWith(
            status: EnTransactionStatus.success,
            message: response.message,
            transactionId: response.transactionId,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnTransactionStatus.failure,
            message: response.message,
          ),
        );
      }
    } on SessionExpiredException catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(status: EnTransactionStatus.failure, message: e.message),
      );

      await onSessionExpired?.call();
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: EnTransactionStatus.failure,
          message: 'حدث خطأ أثناء حذف العملية',
        ),
      );
    }
  }

  Future<void> getTransaction({bool isRefresh = false}) async {
    if (isClosed) return;

    emit(
      state.copyWith(
        getTransactionStatus: EnGetTransactionStatus.loading,
        clearMessage: true,
      ),
    );

    try {
      final response = await transactionRepository.getTransactions();

      response.sort((a, b) {
        return DateTime.parse(
          b.transactionDate,
        ).compareTo(DateTime.parse(a.transactionDate));
      });

      if (isClosed) return;

      final totalIncome = response
          .where((transaction) => transaction.type == 'income')
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      final totalExpense = response
          .where((transaction) => transaction.type == 'expense')
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      emit(
        state.copyWith(
          getTransactionStatus: EnGetTransactionStatus.success,
          transactions: response,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          balance: totalIncome - totalExpense,
          clearMessage: true,
        ),
      );
    } on SessionExpiredException catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          getTransactionStatus: EnGetTransactionStatus.failure,
          message: e.message,
        ),
      );

      await onSessionExpired?.call();
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          getTransactionStatus:
              state.transactions.isEmpty
                  ? EnGetTransactionStatus.failure
                  : EnGetTransactionStatus.success,
          message: 'تعذر تحديث العمليات. تحقق من اتصال الإنترنت وحاول مرة أخرى',
        ),
      );
    }
  }

  Map<String, double> getExpensesByCategory() {
    final selectedMonth = state.selectedAnalysisMonth;
    final expenses = state.transactions.where(
      (transaction) =>
          transaction.type == 'expense' &&
          DateTime.parse(transaction.transactionDate).year ==
              selectedMonth.year &&
          DateTime.parse(transaction.transactionDate).month ==
              selectedMonth.month,
    );

    final Map<String, double> result = {};

    for (var transaction in expenses) {
      result[transaction.categoryName] =
          (result[transaction.categoryName] ?? 0) + transaction.amount;
    }

    return result;
  }

  double getTotalExpensesForSelectedMonth() {
    return getTotalExpensesForMonth(state.selectedAnalysisMonth);
  }

  double getTotalExpensesForMonth(DateTime month) {
    final expenses = state.transactions.where(
      (transaction) =>
          transaction.type == 'expense' &&
          DateTime.parse(transaction.transactionDate).year == month.year &&
          DateTime.parse(transaction.transactionDate).month == month.month,
    );

    return expenses.fold<double>(
      0,
      (sum, transaction) => sum + transaction.amount,
    );
  }

  double getTotalIncomeForSelectedMonth() {
    final selectedMonth = state.selectedAnalysisMonth;
    final incomes = state.transactions.where(
      (transaction) =>
          transaction.type == 'income' &&
          DateTime.parse(transaction.transactionDate).year ==
              selectedMonth.year &&
          DateTime.parse(transaction.transactionDate).month ==
              selectedMonth.month,
    );
    return incomes.fold<double>(
      0,
      (sum, transaction) => sum + transaction.amount,
    );
  }

  double getBalanceForSelectedMonth() {
    final totalIncome = getTotalIncomeForSelectedMonth();
    final totalExpense = getTotalExpensesForSelectedMonth();
    return totalIncome - totalExpense;
  }

  void previousAnalysisMonth() {
    final currentMonth = state.selectedAnalysisMonth;
    final previousMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    emit(state.copyWith(selectedAnalysisMonth: previousMonth));
  }

  void nextAnalysisMonth() {
    final currentMonth = state.selectedAnalysisMonth;
    final now = DateTime.now();

    // منع الانتقال إلى شهر مستقبلي
    if (currentMonth.year == now.year && currentMonth.month == now.month) {
      return;
    }

    final nextMonth = DateTime(currentMonth.year, currentMonth.month + 1);

    // التأكد من عدم تجاوز الشهر الحالي
    if (nextMonth.year > now.year ||
        (nextMonth.year == now.year && nextMonth.month > now.month)) {
      return;
    }

    emit(state.copyWith(selectedAnalysisMonth: nextMonth));
  }

  double getExpenseChangePercentage() {
    final currentMonth = state.selectedAnalysisMonth;
    final previousMonth = DateTime(currentMonth.year, currentMonth.month - 1);

    final currentMonthExpenses = getTotalExpensesForMonth(currentMonth);
    final previousMonthExpenses = getTotalExpensesForMonth(previousMonth);

    if (previousMonthExpenses == 0) {
      return 0;
    }
    final changePercentage =
        ((currentMonthExpenses - previousMonthExpenses) /
            previousMonthExpenses) *
        100;

    return changePercentage;
  }

  bool isIncrease() {
    return getExpenseChangePercentage() > 0;
  }

  Map<DateTime, double> getMonthlyExpenses() {
    final monthlyExpenses = <DateTime, double>{};
    for (final transaction in state.transactions) {
      if (transaction.type != 'expense') {
        continue;
      }
      final month = DateTime(
        DateTime.parse(transaction.transactionDate).year,
        DateTime.parse(transaction.transactionDate).month,
      );
      monthlyExpenses[month] =
          (monthlyExpenses[month] ?? 0) + transaction.amount;
    }
    return monthlyExpenses;
  }

  Map<DateTime, double> getLastSixMonthsExpenses() {
    final monthlyExpenses = getMonthlyExpenses();

    final selectedMonth = state.selectedAnalysisMonth;

    final result = <DateTime, double>{};

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(selectedMonth.year, selectedMonth.month - i);

      result[month] = monthlyExpenses[month] ?? 0;
    }

    return result;
  }

  void resetTransactionStatus() {
    emit(
      state.copyWith(
        status: EnTransactionStatus.initial,
        clearMessage: true,
        clearTransactionId: true,
      ),
    );
  }

  void resetTransactionForm() {
    emit(
      state.copyWith(
        status: EnTransactionStatus.initial,
        clearMessage: true,
        clearTransactionId: true,
        clearSelectedType: true,
        clearSelectedDate: true,
      ),
    );
  }

  String getExpenseComparisonMessage() {
    final currentMonth = state.selectedAnalysisMonth;
    final previousMonth = DateTime(currentMonth.year, currentMonth.month - 1);

    final currentExpenses = getTotalExpensesForMonth(currentMonth);
    final previousExpenses = getTotalExpensesForMonth(previousMonth);

    if (previousExpenses == 0 && currentExpenses == 0) {
      return 'لا توجد مصروفات في الشهرين للمقارنة';
    }

    if (previousExpenses == 0) {
      return 'لا توجد مصروفات في الشهر السابق للمقارنة';
    }

    final changePercentage =
        ((currentExpenses - previousExpenses) / previousExpenses) * 100;

    if (changePercentage > 0) {
      return 'زيادة عن الشهر السابق';
    }

    if (changePercentage < 0) {
      return 'انخفاض عن الشهر السابق';
    }

    return 'لا يوجد تغيير عن الشهر السابق';
  }
}
