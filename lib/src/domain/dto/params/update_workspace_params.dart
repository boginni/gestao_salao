class UpdateWorkspaceParams {
  const UpdateWorkspaceParams({
    required this.name,
    required this.address,
  });

  final String name;

  final String address;

  @override
  bool operator ==(Object other) =>
      other is UpdateWorkspaceParams &&
      other.name == name &&
      other.address == address;

  @override
  int get hashCode => Object.hash(name, address);
}
