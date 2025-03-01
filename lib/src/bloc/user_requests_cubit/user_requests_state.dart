part of 'user_admin_request_count_cubit.dart';
abstract class UserRequestsState extends Equatable{}

class InitialRequestCount extends UserRequestsState{
  @override
  // TODO: implement props
  List<Object?> get props =>[];

}
class UpdateRequestCount extends UserRequestsState{
  final int adminCount;
  final int usersCount;

  UpdateRequestCount({required this.adminCount, required this.usersCount});

  @override
  // TODO: implement props
  List<Object?> get props => [adminCount, usersCount];
}