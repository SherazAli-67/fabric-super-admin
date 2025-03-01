import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'user_requests_state.dart';

class UserAdminRequestCountCubit extends Cubit<UserRequestsState>{
  UserAdminRequestCountCubit() : super(InitialRequestCount());

  void updateRequestCount({required int adminCount, required int userCount}){
    emit(UpdateRequestCount(adminCount: adminCount, usersCount: userCount));
  }
}