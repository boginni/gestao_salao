/// One step of an invoice's life.
///
/// - `issueRequested`: the invoice was created and is about to go to the
///   authority, through the invoice gateway.
/// - `issued`: the authority issued it.
/// - `rejected`: the authority refused it, saying why.
/// - `failed`: no answer from the authority (gateway down, timeout, a refused
///   key): nobody knows yet whether it was issued.
enum InvoiceEventKindEnum { issueRequested, issued, rejected, failed }
