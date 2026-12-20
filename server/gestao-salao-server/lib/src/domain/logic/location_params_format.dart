import '../dto/params/location_params.dart';
import 'address_format.dart';

/// Cleans what was typed and says whether it can be saved. Whether the
/// default PJ belongs to the workspace is checked against the database.
class LocationParamsFormat {
  const LocationParamsFormat({this.addressFormat = const AddressFormat()});

  final AddressFormat addressFormat;

  LocationParams normalize(LocationParams params) {
    final defaultLegalEntityId = params.defaultLegalEntityId?.trim() ?? '';

    return LocationParams(
      name: params.name.trim(),
      address: addressFormat.normalize(params.address),
      defaultLegalEntityId: defaultLegalEntityId.isEmpty
          ? null
          : defaultLegalEntityId,
    );
  }

  /// [params] must be normalized.
  bool isValid(LocationParams params) {
    final hasName = params.name.isNotEmpty;
    final hasValidAddress = addressFormat.isValid(params.address);

    return hasName && hasValidAddress;
  }
}
