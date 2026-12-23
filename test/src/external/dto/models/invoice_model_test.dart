import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_event_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_status_enum.dart';
import 'package:gestao_salao/src/external/dto/models/invoice_model.dart';

void main() {
  test('given the server answer for a rejected invoice '
      'when it is read '
      'then its status and events come with their data and raw bodies', () {
    final invoice = InvoiceModel.fromJson({
      'id': 'invoice-id',
      'series': '1',
      'number': 3,
      'status': 'rejected',
      'createdAt': '2026-12-21T14:00:00.000Z',
      'events': [
        {
          'id': 'first-id',
          'sequence': 1,
          'kind': 'issueRequested',
          'createdAt': '2026-12-21T14:00:00.000Z',
          'createdByEmail': 'owner@example.com',
          'data': {'totalCents': 8000},
          'requestBody': '{"number":3}',
          'responseBody': null,
        },
        {
          'id': 'second-id',
          'sequence': 2,
          'kind': 'rejected',
          'createdAt': '2026-12-21T14:00:01.000Z',
          'createdByEmail': 'owner@example.com',
          'data': {'totalCents': 8000},
          'requestBody': null,
          'responseBody': '{"status":"rejected"}',
        },
      ],
    });

    expect(invoice.status, InvoiceStatusEnum.rejected);
    expect(invoice.events.map((event) => event.kind), [
      InvoiceEventKindEnum.issueRequested,
      InvoiceEventKindEnum.rejected,
    ]);
    expect(invoice.events.first.requestBody, '{"number":3}');
    expect(invoice.events.last.responseBody, '{"status":"rejected"}');
    expect(invoice.createdAt, DateTime.utc(2026, 12, 21, 14));
  });

  test('given a status this app does not know '
      'when it is read '
      'then it reads as failed, so someone looks', () {
    final invoice = InvoiceModel.fromJson({'status': 'cancelled'});

    expect(invoice.status, InvoiceStatusEnum.failed);
    expect(invoice.events, isEmpty);
  });
}
