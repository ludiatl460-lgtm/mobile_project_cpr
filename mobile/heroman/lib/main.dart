import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroman_app/feature/data/datasources/bill_remote_datasource.dart';
import 'package:heroman_app/feature/data/datasources/user_remote_datasource.dart';
import 'package:heroman_app/feature/data/repositories/bill_repository_impl.dart';
import 'package:heroman_app/feature/data/repositories/user_repository_impl.dart';
import 'package:heroman_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:heroman_app/feature/presentation/bloc/user_cubit.dart';
import 'package:heroman_app/feature/presentation/screen/login_screen.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<UserCubit>(
          create: (_) => UserCubit(UserRepositoryImpl(UserRemoteDatasource())),
        ),
        BlocProvider<BillCubit>(
          create: (_) => BillCubit(BillRepositoryImpl(BillRemoteDatasource())),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heroman',
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
