import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masroof_app/core/constants/app_colors.dart';
import 'package:masroof_app/core/widgets/custom_svg_pic.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:masroof_app/features/auth/presentation/screens/login_screen.dart';
import 'package:masroof_app/features/home/presentation/screens/home_screen.dart';
import 'package:masroof_app/features/setting/presentation/screens/setting_screen.dart';
import 'package:masroof_app/features/transactions/data/repository/transaction_repository.dart';
import 'package:masroof_app/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:masroof_app/features/transactions/presentation/screens/analysis_screen.dart';
import 'package:masroof_app/features/transactions/presentation/screens/transactions_list_screen.dart';
import 'package:flutter/services.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _screen = 0;
  DateTime? _lastBackPressed;

  static const MethodChannel _platform = MethodChannel(
    'com.example.masroof_app/app',
  );
  void _onItemTapped(int index) {
    setState(() {
      _screen = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthCubit>().state.user?.id;
    if (userId == null) return const SizedBox.shrink();
    final List<Widget> privateScreen = [
      HomeScreen(onViewAllTap: () => _onItemTapped(1)),
      TransactionsListScreen(),
      AnalysisScreen(),
      SettingScreen(),
    ];
    return BlocListener<AuthCubit, AuthState>(
      listenWhen:
          (previous, current) =>
              current.status == EnumAuthStatus.unauthenticated,
      listener: (context, state) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(message: state.message),
          ),
          (route) => false,
        );
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;

          // إذا لم يكن المستخدم في الرئيسية
          if (_screen != 0) {
            setState(() {
              _screen = 0;
            });

            _lastBackPressed = null;
            return;
          }

          // إذا كان المستخدم في الرئيسية
          final now = DateTime.now();

          if (_lastBackPressed != null &&
              now.difference(_lastBackPressed!) < const Duration(seconds: 2)) {
            _platform.invokeMethod('moveTaskToBack');
            return;
          }

          _lastBackPressed = now;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('اضغط مرة أخرى للخروج من التطبيق'),
                duration: Duration(seconds: 2),
              ),
            );
        },
        child: BlocProvider(
          create: (context) {
            return TransactionCubit(
              context.read<TransactionRepository>(),
              onSessionExpired: () async {
                await context.read<AuthCubit>().logout(
                  message:
                      'انتهت صلاحية جلسة تسجيل الدخول، يرجى تسجيل الدخول مرة أخرى',
                );
              },
            )..getTransaction();
          },
          child: Scaffold(
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _screen,
              onTap: _onItemTapped,

              backgroundColor: AppLightColors.icons3BackColor,
              selectedItemColor: AppLightColors.primaryNumberColor,
              unselectedItemColor: AppLightColors.mainTextColor,
              selectedFontSize: 16,
              unselectedFontSize: 16,
              type: BottomNavigationBarType.fixed,
              items: [
                BottomNavigationBarItem(
                  // icon: SvgPicture.asset("assets/icons/home.svg"),
                  icon: CustomSvgPic(
                    path: "assets/icons/home.svg",
                    withColor: true,
                  ),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: CustomSvgPic(
                    path: "assets/icons/operation.svg",
                    withColor: false,
                  ),
                  label: 'العمليات',
                ),
                BottomNavigationBarItem(
                  icon: CustomSvgPic(
                    path: "assets/icons/report.svg",
                    withColor: false,
                  ),
                  label: 'التقارير',
                ),
                BottomNavigationBarItem(
                  icon: CustomSvgPic(
                    path: "assets/icons/setting.svg",
                    withColor: false,
                  ),
                  label: 'الإعدادات',
                ),
              ],
            ),
            //       floatingActionButton: kDebugMode
            // ? FloatingActionButton(
            //     onPressed: () async {
            //       final repository = context.read<AuthRepository>();

            //       final token = await repository.getTokenForTesting();

            //       if (!mounted) return;

            //       if (token == null || token.isEmpty) {
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           const SnackBar(
            //             content: Text('Token not found'),
            //           ),
            //         );
            //         return;
            //       }

            //       await Clipboard.setData(
            //         ClipboardData(text: token),
            //       );

            //       ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(
            //           content: Text('Token copied successfully'),
            //         ),
            //       );
            //     },
            //     child: const Icon(Icons.copy),
            //   )
            // : null,
            body: SafeArea(child: privateScreen[_screen]),
          ),
        ),
      ),
    );
  }
}
