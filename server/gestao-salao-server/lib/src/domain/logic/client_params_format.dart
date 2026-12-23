import '../dto/params/client_params.dart';
import 'cpf_format.dart';

/// Cleans what was typed and says whether it can be saved: a name, and a
/// valid CPF when one is given.
class ClientParamsFormat {
  const ClientParamsFormat({this.cpfFormat = const CpfFormat()});

  final CpfFormat cpfFormat;

  ClientParams normalize(ClientParams params) {
    return ClientParams(
      name: params.name.trim(),
      cpf: cpfFormat.normalize(params.cpf),
      email: params.email.trim().toLowerCase(),
      phone: params.phone.trim(),
    );
  }

  /// [params] must be normalized.
  bool isValid(ClientParams params) {
    final hasName = params.name.isNotEmpty;
    final hasNoCpf = params.cpf.isEmpty;
    final hasValidCpf = hasNoCpf || cpfFormat.isValid(params.cpf);

    return hasName && hasValidCpf;
  }
}
