
import 'package:flutter_test/flutter_test.dart';
import 'package:masroof_app/features/categories/data/repository/category_repository.dart';
import 'package:masroof_app/features/categories/data/services/category_service.dart';

class FakeCategoryService extends CategoryService {
  FakeCategoryService();

  Map<String, dynamic> response = {
    'status': true,
    'message': 'Success',
    'categories': [],
  };

  bool throwError = false;
  String? requestedType;

  @override
  Future<Map<String, dynamic>> getCategories({
    required String type,
  }) async {
    requestedType = type;

    if (throwError) {
      throw Exception('Service error');
    }

    return response;
  }
}

void main() {
  late FakeCategoryService fakeService;
  late CategoryRepository repository;

  setUp(() {
    fakeService = FakeCategoryService();
    repository = CategoryRepository(
      categoryService: fakeService,
    );
  });

  group('CategoryRepository Tests', () {
    test('Get categories successfully', () async {
      fakeService.response = {
        'status': true,
        'message': 'Categories loaded successfully',
        'categories': [
          {
            'category_id': 1,
            'category_name': 'Food',
          },
          {
            'category_id': 2,
            'category_name': 'Transport',
          },
        ],
      };

      final result = await repository.getCategories('expense');

      expect(result.status, isTrue);
      expect(result.message, 'Categories loaded successfully');
      expect(result.categories.length, 2);
      expect(result.categories[0].categoryId, 1);
      expect(result.categories[0].categoryName, 'Food');
      expect(result.categories[1].categoryId, 2);
      expect(result.categories[1].categoryName, 'Transport');
      expect(fakeService.requestedType, 'expense');
    });

    test('Get categories with empty list', () async {
      fakeService.response = {
        'status': true,
        'message': 'No categories found',
        'categories': [],
      };

      final result = await repository.getCategories('income');

      expect(result.status, isTrue);
      expect(result.categories, isEmpty);
      expect(fakeService.requestedType, 'income');
    });

    test('Get categories with failure response', () async {
      fakeService.response = {
        'status': false,
        'message': 'Failed to load categories',
        'categories': [],
      };

      final result = await repository.getCategories('expense');

      expect(result.status, isFalse);
      expect(result.message, 'Failed to load categories');
      expect(result.categories, isEmpty);
    });

    test('Get categories propagates service exception', () async {
      fakeService.throwError = true;

      expect(
        () => repository.getCategories('expense'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
