/// Where a session stands. Only the server records when it started and
/// ended.
enum SessionStateEnum {
  scheduled,
  ongoing,
  cancelled,
  completed,
}
