import 'package:split_smart_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Expense settlement endpoints', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'creates, lists, marks as paid with optional note, and confirms a settlement',
      () async {
        final group = await endpoints.expense.createGroup(
          sessionBuilder,
          'Manali Trip',
        );
        final groupId = group.id!;

        final created = await endpoints.expense.createSettlement(
          sessionBuilder,
          Settlement(
            groupId: groupId,
            fromMember: 'Rahul',
            toMember: 'Aman',
            amount: 500,
            status: 'paid',
          ),
        );
        expect(created.id, isNotNull);
        expect(created.status, 'pending');

        final listed = await endpoints.expense.getSettlements(
          sessionBuilder,
          groupId,
        );
        expect(listed, hasLength(1));
        expect(listed.first.id, created.id);

        final paidWithNote = await endpoints.expense.markAsPaid(
          sessionBuilder,
          created.id!,
          '  UTR123456  ',
        );
        expect(paidWithNote.status, 'paid');
        expect(paidWithNote.utrNote, 'UTR123456');

        final paidWithoutNote = await endpoints.expense.markAsPaid(
          sessionBuilder,
          created.id!,
          '   ',
        );
        expect(paidWithoutNote.status, 'paid');
        expect(paidWithoutNote.utrNote, isNull);

        final confirmed = await endpoints.expense.confirmReceipt(
          sessionBuilder,
          created.id!,
        );
        expect(confirmed.status, 'confirmed');

        // Confirming again is idempotent.
        final confirmedAgain = await endpoints.expense.confirmReceipt(
          sessionBuilder,
          created.id!,
        );
        expect(confirmedAgain.status, 'confirmed');

        // Already-confirmed settlement cannot be reverted to 'paid'.
        await expectLater(
          endpoints.expense.markAsPaid(sessionBuilder, created.id!, 'revert'),
          throwsException,
        );

        // Strict group isolation: a second group sees no settlements from group 1.
        final otherGroup = await endpoints.expense.createGroup(
          sessionBuilder,
          'Goa Trip',
        );
        final otherList = await endpoints.expense.getSettlements(
          sessionBuilder,
          otherGroup.id!,
        );
        expect(otherList, isEmpty);

        // Rounding on createSettlement.
        final rounded = await endpoints.expense.createSettlement(
          sessionBuilder,
          Settlement(
            groupId: otherGroup.id!,
            fromMember: ' A ',
            toMember: ' B ',
            amount: 12.345,
          ),
        );
        expect(rounded.fromMember, 'A');
        expect(rounded.toMember, 'B');
        expect(rounded.amount, 12.35);
      },
    );
  });
}
