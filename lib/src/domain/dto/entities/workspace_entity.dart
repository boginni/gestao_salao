class WorkspaceEntity {
  const WorkspaceEntity({
    required this.id,
    required this.name,
    required this.address,
  });

  final String id;

  final String name;

  final String address;

  @override
  bool operator ==(Object other) =>
      other is WorkspaceEntity &&
      other.id == id &&
      other.name == name &&
      other.address == address;

  @override
  int get hashCode => Object.hash(id, name, address);
}
