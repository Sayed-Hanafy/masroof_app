import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masroof_app/core/constants/app_colors.dart';
import 'package:masroof_app/core/constants/app_size.dart';
import 'package:masroof_app/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:masroof_app/features/transactions/presentation/screens/transactions_details_screen.dart';
import 'package:masroof_app/features/transactions/presentation/widgets/search_textbox.dart';

class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<String> category = ['المصروفات', 'الدخل', 'الكل'];

  String searchText = '';
  String selectedCategory = 'الكل';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.notification_add_outlined),
              Spacer(),
              Text('قائمة العمليات'),
            ],
          ),
        ),
      ),
      body: BlocBuilder<TransactionCubit, TransactionState>(
        builder: (context, state) {
          if (state.getTransactionStatus == EnGetTransactionStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.getTransactionStatus == EnGetTransactionStatus.failure) {
            return Center(
              child: Text(state.message ?? 'فشل في تحميل العمليات'),
            );
          }

          final transactions =
              state.transactions.where((transaction) {
                final query = searchText.trim().toLowerCase();

                final matchesSearch =
                    transaction.description.toLowerCase().contains(query) ||
                    transaction.categoryName.toLowerCase().contains(query) ||
                    transaction.amount.toString().contains(query) ||
                    transaction.transactionDate.toLowerCase().contains(query);

                final matchesCategory =
                    selectedCategory == 'الكل' ||
                    (selectedCategory == 'المصروفات' &&
                        transaction.type == 'expense') ||
                    (selectedCategory == 'الدخل' &&
                        transaction.type == 'income');

                return matchesSearch && matchesCategory;
              }).toList();

          return Padding(
            padding: EdgeInsets.all(AppSize.ph16),
            child: Column(
              children: [
                SearchTextbox(
                  controller: searchController,
                  hintText: 'بحث عن معاملة',
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),

                SizedBox(height: AppSize.h16),

                SizedBox(
                  height: 50,
                  child: ListView.separated(
                    itemCount: category.length,
                    scrollDirection: Axis.horizontal,
                    separatorBuilder: (context, index) {
                      return SizedBox(width: AppSize.w16);
                    },
                    itemBuilder: (context, index) {
                      final item = category[index];
                      final isSelected = selectedCategory == item;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedCategory = item;
                          });
                        },
                        child: Container(
                          width: 100,
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? AppLightColors.primaryColor
                                    : AppLightColors.wightColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppLightColors.primaryColor,
                              width: 1,
                            ),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            item,
                            style: TextStyle(
                              color:
                                  isSelected
                                      ? AppLightColors.wightColor
                                      : AppLightColors.primaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: AppSize.h16),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await context.read<TransactionCubit>().getTransaction(
                        isRefresh: true,
                      );

                      if (!context.mounted) return;

                      final message =
                          context.read<TransactionCubit>().state.message;

                      if (message != null) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(message)));
                      }
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: transactions.isEmpty ? 1 : transactions.length,
                      itemBuilder: (context, index) {
                        if (transactions.isEmpty) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Text(
                                searchText.isNotEmpty ||
                                        selectedCategory != 'الكل'
                                    ? 'لا توجد عمليات مطابقة للبحث'
                                    : 'لا توجد عمليات حتى الآن',
                              ),
                            ),
                          );
                        }

                        final transaction = transactions[index];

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
                              '${transaction.categoryName} • '
                              '${transaction.transactionDate}',
                            ),
                            leading: Icon(
                              transaction.type == 'income'
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                            ),
                            trailing: Text(
                              '${transaction.amount.toStringAsFixed(2)} EGP',
                              style: TextStyle(
                                color: AppLightColors.primaryColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
