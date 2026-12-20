/// What the shell's navigation opens: the workspace's modules, then the
/// signed-in user's account and the app's settings.
enum WorkspaceModuleEnum {
  dashboard,
  schedule,
  clients,
  services,
  products,
  workers,
  financial,
  admin,
  account,
  settings;

  bool get isWorkspaceModule => this != account && this != settings;
}
