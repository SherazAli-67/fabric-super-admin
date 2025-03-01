import 'package:fabric_admin/src/bloc/authentication_bloc/authentication_bloc.dart';
import 'package:fabric_admin/src/features/authentication/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'src/bloc/categories_bloc/categories_cubit.dart';
import 'src/bloc/sub_categories_bloc/sub_categories_cubit.dart';
import 'src/features/request_pendinng_approval.dart';
import 'src/global.dart';

void main() async{
  // Set landscape orientation
  WidgetsFlutterBinding.ensureInitialized();
  await GlobalInitialization.initGlobalConfig();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_)=> AuthCubit()),
        BlocProvider(create: (_)=> CategoriesCubit()),
        BlocProvider(create: (_)=> SubCategoriesCubit()),

      ],
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fabric Studio Admin',
          theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              useMaterial3: true,
              fontFamily: 'Gotham'
          ),
          home: FirebaseAuth.instance.currentUser == null
              ? const LoginUI()
              : const RequestPendingApprovalPage()),
    );
  }
}

