import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masroof_app/core/constants/app_colors.dart';
import 'package:masroof_app/core/constants/app_size.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:masroof_app/features/categories/data/repository/category_repository.dart';
import 'package:masroof_app/features/categories/presentation/cubit/cubit/category_cubit.dart';
import 'package:masroof_app/features/home/presentation/widgets/income_card.dart';
import 'package:masroof_app/features/home/presentation/widgets/outcome_card.dart';
import 'package:masroof_app/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:masroof_app/features/transactions/presentation/screens/transactions_add_screen.dart';
import 'package:masroof_app/features/transactions/presentation/screens/transactions_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onViewAllTap;

  const HomeScreen({super.key, required this.onViewAllTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        backgroundColor: AppLightColors.primaryColor,
        child: Icon(Icons.add, color: AppLightColors.wightColor),

        onPressed: () async {
          final transactionCubit = context.read<TransactionCubit>();
          transactionCubit.resetTransactionForm();

          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: transactionCubit),
                      BlocProvider(
                        create:
                            (_) => CategoryCubit(
                              context.read<CategoryRepository>(),
                            ),
                      ),
                    ],
                    child: AddTransactionsScreen(),
                  ),
            ),
          );
          if (result == true) {
            await transactionCubit.getTransaction();
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('تمت إضافة العملية بنجاح')));
          }
        },
      ),
      appBar: AppBar(
        //centerTitle: true,
        title: Padding(
          padding: const EdgeInsets.all(20),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              return Row(
                children: [
                  IconButton(
                    onPressed: () {
                      context.read<AuthCubit>().logout();
                    },
                    icon: const Icon(Icons.logout),
                  ),
                  const Icon(Icons.notification_add_outlined),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'الرئيسية',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      state.user?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                return Stack(
                  children: [
                    Container(
                      width: AppSize.w350,
                      height: AppSize.h168,
                      decoration: BoxDecoration(
                        color: AppLightColors.primaryColor,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: AppSize.w111,
                          height: AppSize.h111,
                          decoration: BoxDecoration(
                            color: AppLightColors.wightColor.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                "الرصيد الحالي",
                                style: TextStyle(
                                  color: AppLightColors.wightColor,
                                  fontSize: AppSize.sp12,
                                ),
                              ),
                              Text(
                                "${state.balance.toStringAsFixed(2)} EGP",
                                style: TextStyle(
                                  color: AppLightColors.wightColor,
                                  fontSize: AppSize.sp20,
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppLightColors.wightColor
                                      .withAlpha(30),
                                  foregroundColor: AppLightColors.wightColor,
                                ),
                                onPressed: () {},
                                child: const Text('تحليل المصاريف'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: AppSize.h24),
            BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                return Row(
                  children: [
                    CustomOutcomeCard(totalExpense: state.totalExpense),
                    const SizedBox(width: 8),
                    CustomIncomeCard(totalIncome: state.totalIncome),
                  ],
                );
              },
            ),
            SizedBox(height: AppSize.h24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onViewAllTap,
                    child: Text(
                      "عرض الكل",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        color: AppLightColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "العمليات الأخيرة",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 20,
                      color: AppLightColors.mainTextColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSize.h24),
            Expanded(
              child: BlocBuilder<TransactionCubit, TransactionState>(
                builder: (context, state) {
                  if (state.getTransactionStatus ==
                      EnGetTransactionStatus.loading) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (state.getTransactionStatus ==
                      EnGetTransactionStatus.failure) {
                    return Center(
                      child: Text(state.message ?? 'فشل في تحميل العمليات'),
                    );
                  }
                  if (state.getTransactionStatus ==
                          EnGetTransactionStatus.success &&
                      state.transactions.isEmpty) {
                    return Center(child: Text('لا توجد عمليات'));
                  }
                  final recentTransactions =
                      state.transactions.take(5).toList();

                  return ListView.builder(
                    itemCount: recentTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = recentTransactions[index];

                      return Card(
                        color: AppLightColors.wightColor,
                        child: ListTile(
                          onTap: () async {
                            final transactionCubit =
                                context.read<TransactionCubit>();

                            final deleted = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => BlocProvider.value(
                                      value: transactionCubit,
                                      child: TransactionDetailsScreen(
                                        transaction: transaction,
                                      ),
                                    ),
                              ),
                            );

                            if (deleted == true && context.mounted) {
                              await transactionCubit.getTransaction();
                            }
                          },
                          title: Text(transaction.description),
                          subtitle: Text(
                            ' ${transaction.categoryName} • ${transaction.transactionDate} ',
                          ),
                          leading: Icon(Icons.arrow_forward_ios),
                          trailing: Text(
                            '${transaction.amount.toStringAsFixed(2)} EGP',
                            style: TextStyle(
                              color: AppLightColors.primaryColor,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
