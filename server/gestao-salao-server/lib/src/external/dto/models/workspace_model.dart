import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceModel extends WorkspaceEntity {
  const WorkspaceModel({
    required super.id,
    required super.name,
    required super.address,
  });

  factory WorkspaceModel.fromColumns(Map<String, dynamic> columns) {
    return WorkspaceModel(
      id: columns['id'].toString(),
      name: columns['name'] as String,
      address: columns['address'] as String,
    );
  }

  Map<String, dynamic> toChangeData() {
    return {'name': name, 'address': address};
  }
}
