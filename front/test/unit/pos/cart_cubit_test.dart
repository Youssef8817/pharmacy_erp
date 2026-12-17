import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/pos_state.dart';

void main() {
  group('CartCubit', () {
    late CartCubit cartCubit;

    const testItem1 = CartItem(
      drugId: 1,
      drugNameAr: 'دواء 1',
      drugNameEn: 'Drug 1',
      qty: 1,
      unitPriceCents: 1000,
      batchId: 1,
      batchExpiry: '2025-12-31',
    );

    const testItem2 = CartItem(
      drugId: 2,
      drugNameAr: 'دواء 2',
      drugNameEn: 'Drug 2',
      qty: 2,
      unitPriceCents: 500,
      batchId: 2,
      batchExpiry: '2025-11-30',
    );

    setUp(() {
      cartCubit = CartCubit();
    });

    tearDown(() async {
      await cartCubit.close();
    });

    group('addItem', () {
      blocTest<CartCubit, CartState>(
        'adds new item to empty cart',
        build: () => cartCubit,
        act: (cubit) => cubit.addItem(testItem1),
        expect: () => [
          isA<CartState>().having((s) => s.items, 'items', [testItem1]),
        ],
      );

      blocTest<CartCubit, CartState>(
        'increments quantity when adding existing item',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) => cubit.addItem(testItem1.copyWith(qty: 1)),
        expect: () => [
          isA<CartState>().having((s) => s.items.single.qty, 'qty', 2),
        ],
      );

      blocTest<CartCubit, CartState>(
        'adds different item to cart',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) => cubit.addItem(testItem2),
        expect: () => [
          isA<CartState>().having((s) => s.items.length, 'length', 2),
        ],
      );

      blocTest<CartCubit, CartState>(
        'keeps same drug on different batches as separate lines',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) => cubit.addItem(
          testItem1.copyWith(batchId: 99, batchExpiry: '2026-01-01'),
        ),
        expect: () => [
          isA<CartState>().having((s) => s.items.length, 'length', 2),
        ],
      );
    });

    group('removeItem', () {
      blocTest<CartCubit, CartState>(
        'removes item from cart',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1, testItem2]),
        act: (cubit) => cubit.removeItem(testItem1.drugId, testItem1.batchId),
        expect: () => [
          isA<CartState>()
              .having((s) => s.items.length, 'length', 1)
              .having((s) => s.items.single.drugId, 'drugId', testItem2.drugId),
        ],
      );
    });

    group('updateQuantity', () {
      blocTest<CartCubit, CartState>(
        'updates item quantity',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) =>
            cubit.updateQuantity(testItem1.drugId, testItem1.batchId, 5),
        expect: () => [
          isA<CartState>().having((s) => s.items.single.qty, 'qty', 5),
        ],
      );

      blocTest<CartCubit, CartState>(
        'removes item when quantity set to 0',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) =>
            cubit.updateQuantity(testItem1.drugId, testItem1.batchId, 0),
        expect: () => [
          isA<CartState>().having((s) => s.items.isEmpty, 'isEmpty', true),
        ],
      );
    });

    group('updateDiscount', () {
      blocTest<CartCubit, CartState>(
        'clamps discount to the subtotal',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1]),
        act: (cubit) => cubit.updateDiscount(999999),
        expect: () => [
          isA<CartState>().having(
            (s) => s.discountCents,
            'discountCents',
            1000,
          ),
        ],
      );

      blocTest<CartCubit, CartState>(
        'clamps negative discount to zero',
        build: () => cartCubit,
        seed: () => const CartState(items: [testItem1], discountCents: 500),
        act: (cubit) => cubit.updateDiscount(-50),
        expect: () => [
          isA<CartState>().having((s) => s.discountCents, 'discountCents', 0),
        ],
      );
    });

    group('setAmountPaid', () {
      blocTest<CartCubit, CartState>(
        'updates amount paid',
        build: () => cartCubit,
        act: (cubit) => cubit.setAmountPaid(2000),
        expect: () => [
          isA<CartState>().having(
            (s) => s.amountPaidCents,
            'amountPaidCents',
            2000,
          ),
        ],
      );
    });

    group('clear', () {
      blocTest<CartCubit, CartState>(
        'clears all cart data',
        build: () => cartCubit,
        seed: () => const CartState(
          items: [testItem1, testItem2],
          discountCents: 500,
          paymentMethod: 'card',
          amountPaidCents: 2000,
        ),
        act: (cubit) => cubit.clear(),
        expect: () => [
          isA<CartState>()
              .having((s) => s.items.isEmpty, 'itemsEmpty', true)
              .having((s) => s.discountCents, 'discountCents', 0)
              .having((s) => s.paymentMethod, 'paymentMethod', 'cash')
              .having((s) => s.amountPaidCents, 'amountPaidCents', 0),
        ],
      );
    });

    group('calculations', () {
      test('calculates subtotal correctly', () {
        final state = CartState(
          items: [testItem1.copyWith(qty: 2), testItem2.copyWith(qty: 1)],
        );
        expect(state.subtotal, 2500);
      });

      test('effective discount never exceeds subtotal', () {
        const state = CartState(items: [testItem1], discountCents: 5000);
        expect(state.effectiveDiscount, 1000);
        expect(state.total, 0);
      });

      test('calculates change correctly', () {
        const state = CartState(items: [testItem1], amountPaidCents: 1500);
        expect(state.change, 500);
        expect(state.canPay, isTrue);
      });

      test('canPay is false when amount paid is below total', () {
        const state = CartState(items: [testItem1], amountPaidCents: 100);
        expect(state.canPay, isFalse);
      });
    });
  });
}
