import '../../../domain/dto/params/add_member_params.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/member_already_exists_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/member_repository.dart';
import 'workspace_member_addition_store.dart';

class WorkspaceMemberAdditionController {
  const WorkspaceMemberAdditionController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final MemberRepository repository;

  final WorkspaceMemberAdditionStore store;

  final String? workspaceId;

  /// The store is kept between visits: one opened after an addition starts a
  /// new one, while an unfinished one keeps what the user typed.
  void init() {
    final isMissingWorkspaceId = workspaceId?.isEmpty ?? true;

    if (isMissingWorkspaceId) {
      store.state = WorkspaceMemberAdditionStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final wasMemberAdded =
        store.state is WorkspaceMemberAdditionStoreSuccessState;

    if (wasMemberAdded) {
      store.emailController.clear();
      store.nameController.clear();
      store.additionFailure = null;
      store.state = WorkspaceMemberAdditionStoreState.initial();
    }
  }

  /// Being denied or adding someone twice are answers the form shows, so only
  /// other failures are reported.
  Future<void> add() async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isSaveBlocked = !isFormValid || store.isSaving;

    if (isSaveBlocked) {
      return;
    }

    store.additionFailure = null;
    store.isSaving = true;

    final result = await repository.add(
      workspaceId ?? '',
      AddMemberParams(
        email: store.emailController.text,
        name: store.nameController.text,
        role: store.role,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      final failure = result.failure;
      final isExpectedAnswer =
          failure is MemberAlreadyExistsFailure ||
          failure is WorkspaceAccessDeniedFailure;

      store.additionFailure = failure;

      if (isExpectedAnswer) {
        return;
      }

      failure.throwError();
    }

    store.state = WorkspaceMemberAdditionStoreState.success(result.success);
  }
}
