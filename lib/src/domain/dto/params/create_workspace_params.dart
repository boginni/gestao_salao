class CreateWorkspaceParams {
  const CreateWorkspaceParams({
    required this.name,
    required this.address,
  });

  final String name;

  final String address;

  @override
  bool operator ==(Object other) =>
      other is CreateWorkspaceParams &&
      other.name == name &&
      other.address == address;

  @override
  int get hashCode => Object.hash(name, address);
}
