
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:masroof_app/features/categories/data/models/category_model.dart';
import 'package:masroof_app/features/categories/data/models/category_response_model.dart';
import 'package:masroof_app/features/categories/data/repository/category_repository.dart';
import 'package:masroof_app/features/categories/data/services/category_service.dart';
import 'package:masroof_app/features/categories/presentation/cubit/cubit/category_cubit.dart';

class FakeCategoryRepository extends CategoryRepository {
  FakeCategoryRepository()
      : super(categoryService: CategoryService());

  CategoryResponseModel response = CategoryResponseModel(
    status: true,
    message: 'Categories loaded successfully',
    categories: [],
  );

  bool throwError = false;
  String? requestedType;
  Completer<CategoryResponseModel>? completer;

  @override
  Future<CategoryResponseModel> getCategories(String type) async {
    requestedType = type;

    if (throwError) {
      throw Exception('Server error');
    }

    if (completer != null) {
      return completer!.future;
    }

    return response;
  }
}

void main() {
  late FakeCategoryRepository fakeRepository;
  late CategoryCubit cubit;

  final categories = [
    CategoryModel(categoryId: 1, categoryName: 'Food'),
    CategoryModel(categoryId: 2, categoryName: 'Transport'),
    CategoryModel(categoryId: 3, categoryName: 'Shopping'),
  ];

  setUp(() {
    fakeRepository = FakeCategoryRepository();
    cubit = CategoryCubit(fakeRepository);
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  group('CategoryCubit - Get Categories Tests', () {
    test('Get categories successfully', () async {
      fakeRepository.response = CategoryResponseModel(
        status: true,
        message: 'Categories loaded successfully',
        categories: categories,
      );

      await cubit.getCategories('expense');

      expect(cubit.state.status, EnCategoryStatus.success);
      expect(cubit.state.categories.length, 3);
      expect(cubit.state.categories[0].categoryName, 'Food');
      expect(
        cubit.state.message,
        'Categories loaded successfully',
      );
      expect(fakeRepository.requestedType, 'expense');
    });

    test('Get categories failure when response status is false', () async {
      fakeRepository.response = CategoryResponseModel(
        status: false,
        message: 'Failed to load categories',
        categories: [],
      );

      await cubit.getCategories('expense');

      expect(cubit.state.status, EnCategoryStatus.failure);
      expect(cubit.state.message, 'Failed to load categories');
      expect(cubit.state.categories, isEmpty);
    });

    test('Get categories handles exception', () async {
      fakeRepository.throwError = true;

      await cubit.getCategories('expense');

      expect(cubit.state.status, EnCategoryStatus.failure);
      expect(
        cubit.state.message,
        'حدث خطأ أثناء جلب الفئات',
      );
    });

    test('Select category automatically when it exists', () async {
      fakeRepository.response = CategoryResponseModel(
        status: true,
        message: 'Success',
        categories: categories,
      );

      await cubit.getCategories(
        'expense',
        selectedCategoryId: 2,
      );

      expect(cubit.state.status, EnCategoryStatus.success);
      expect(cubit.state.selectedCategoryId, 2);
    });

    test('Do not select category automatically when it does not exist',
        () async {
      fakeRepository.response = CategoryResponseModel(
        status: true,
        message: 'Success',
        categories: categories,
      );

      await cubit.getCategories(
        'expense',
        selectedCategoryId: 99,
      );

      expect(cubit.state.selectedCategoryId, isNull);
    });

    test('Get categories without selected category ID', () async {
      fakeRepository.response = CategoryResponseModel(
        status: true,
        message: 'Success',
        categories: categories,
      );

      cubit.selectedCategory(2);

      await cubit.getCategories('expense');

      expect(cubit.state.status, EnCategoryStatus.success);
      expect(cubit.state.selectedCategoryId, isNull);
    });

    test('Loading state is emitted before successful response', () async {
      fakeRepository.completer =
          Completer<CategoryResponseModel>();

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          predicate<CategoryState>(
            (state) => state.status == EnCategoryStatus.loading,
          ),
          predicate<CategoryState>(
            (state) => state.status == EnCategoryStatus.success,
          ),
        ]),
      );

      final future = cubit.getCategories('income');

      fakeRepository.completer!.complete(
        CategoryResponseModel(
          status: true,
          message: 'Success',
          categories: categories,
        ),
      );

      await future;
      await expectation;
    });
  });

  group('CategoryCubit - Selection Tests', () {
    test('Select category', () {
      cubit.selectedCategory(2);

      expect(cubit.state.selectedCategoryId, 2);
    });

    test('Clear selected category', () {
      cubit.selectedCategory(2);

      cubit.clearSelectedCategory();

      expect(cubit.state.selectedCategoryId, isNull);
    });
  });

  group('CategoryCubit - Closed Cubit Tests', () {
    test('Do not execute getCategories when Cubit is closed', () async {
      await cubit.close();

      await cubit.getCategories('expense');

      expect(cubit.isClosed, isTrue);
      expect(fakeRepository.requestedType, isNull);
    });
  });
}
