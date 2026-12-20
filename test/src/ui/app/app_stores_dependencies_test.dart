import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/app/app_stores_dependencies.dart';
import 'package:gestao_salao/src/ui/workspace_members/controllers/workspace_members_store.dart';

void main() {
  late AppStoresDependencies dependencies;

  setUp(() {
    dependencies = AppStoresDependencies();
  });

  test('given a kept store '
      'when it is asked for again '
      'then it is the same one, one per workspace', () {
    final downtownStore = dependencies.keep(
      WorkspaceMembersStore.new,
      workspaceId: 'downtown',
    );

    expect(
      dependencies.keep(WorkspaceMembersStore.new, workspaceId: 'downtown'),
      same(downtownStore),
    );
    expect(
      dependencies.keep(WorkspaceMembersStore.new, workspaceId: 'uptown'),
      isNot(same(downtownStore)),
    );
  });

  test('given a kept store '
      'when the stores are reset, as on an account switch, '
      'then a new one is made', () async {
    final keptStore = dependencies.keep(WorkspaceMembersStore.new);

    await dependencies.reset();

    expect(
      dependencies.keep(WorkspaceMembersStore.new),
      isNot(same(keptStore)),
    );
  });
}
