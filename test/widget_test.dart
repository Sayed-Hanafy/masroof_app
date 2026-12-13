import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:masroof_app/features/auth/data/models/user_model.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:masroof_app/features/auth/presentation/screens/auth_gate.dart';
import 'package:masroof_app/features/auth/presentation/screens/login_screen.dart';
import 'package:masroof_app/features/navigation/main_screens.dart';

import 'package:masroof_app/features/transactions/data/models/transaction_data_model.dart';
import 'package:masroof_app/features/transactions/data/repository/transaction_repository.dart';
import 'package:masroof_app/features/transactions/data/services/transaction_service.dart';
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

class FakeAuthCubit extends Cubit<AuthState> implements AuthCubit {
  FakeAuthCubit() : super(const AuthState());

  void setUnauthenticated() {
    emit(state.copyWith(status: EnumAuthStatus.unauthenticated));
  }

  void setChecking() {
    emit(state.copyWith(status: EnumAuthStatus.checking));
  }

  void setAuthenticated() {
    emit(
      state.copyWith(
        status: EnumAuthStatus.authenticated,
        user: UserModel(id: 17, name: 'Test User', email: 'test@example.com'),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTransactionRepository extends TransactionRepository {
  FakeTransactionRepository()
    : super(
        transactionService: TransactionService(
          authLocalDataSource: FakeAuthLocalDataSource(),
        ),
      );

  @override
  Future<List<TransactionDataModel>> getTransactions() async {
    return [];
  }
}

void main() {
  late FakeAuthCubit authCubit;
  late FakeTransactionRepository fakeTransactionRepository;

  setUp(() {
    authCubit = FakeAuthCubit();
    fakeTransactionRepository = FakeTransactionRepository();
  });

  tearDown(() async {
    await authCubit.close();
  });

  Widget buildTestApp() {
    return ScreenUtilInit(
      designSize: const Size(390, 884),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          home: RepositoryProvider<TransactionRepository>.value(
            value: fakeTransactionRepository,
            child: BlocProvider<AuthCubit>.value(
              value: authCubit,
              child: const AuthGate(),
            ),
          ),
        );
      },
    );
  }

  Future<void> prepareTestScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('AuthGate Widget Tests', () {
    testWidgets('يعرض مؤشر التحميل أثناء التحقق من حالة تسجيل الدخول', (
      WidgetTester tester,
    ) async {
      await prepareTestScreen(tester);

      authCubit.setChecking();
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('يعرض مؤشر التحميل في الحالة الأولية', (
      WidgetTester tester,
    ) async {
      await prepareTestScreen(tester);

      await tester.pumpWidget(buildTestApp());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('يعرض شاشة تسجيل الدخول عندما يكون المستخدم غير مسجل', (
      WidgetTester tester,
    ) async {
      await prepareTestScreen(tester);

      authCubit.setUnauthenticated();
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('مرحباً بك في مصروف'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('يعرض الشاشة الرئيسية عندما يكون المستخدم مسجل الدخول', (
      WidgetTester tester,
    ) async {
      await prepareTestScreen(tester);

      authCubit.setAuthenticated();
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(MainScreen), findsOneWidget);
    });
  });
}
