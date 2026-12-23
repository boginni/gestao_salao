/// What issuing an invoice for one service sale sends: everything else is
/// copied from these records when the invoice is created.
class InvoiceIssuingParams {
  const InvoiceIssuingParams({
    required this.legalEntityId,
    required this.clientId,
    required this.catalogItemId,
  });

  final String legalEntityId;

  final String clientId;

  final String catalogItemId;
}
