import 'dart:ui';

import 'package:customer_app/feature/data/datasources/bill_remote_datasource.dart';
import 'package:customer_app/feature/data/datasources/customer_remote_datasource.dart';
import 'package:customer_app/feature/data/datasources/mechanic_remote_datasource.dart';
import 'package:customer_app/feature/data/datasources/user_remote_datasource.dart';
import 'package:customer_app/feature/data/repositories/bill_repository_impl.dart';
import 'package:customer_app/feature/data/repositories/customer_repository_impl.dart';
import 'package:customer_app/feature/data/repositories/job_repository_iml.dart';
import 'package:customer_app/feature/data/repositories/mechanic_repository_impl.dart';
import 'package:customer_app/feature/data/repositories/user_repository_impl.dart';
import 'package:customer_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/customer_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/mechanic_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/user_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/job_cubit.dart';
import 'package:customer_app/feature/data/datasources/job_remote_datasource.dart';
import 'package:customer_app/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

void main() {
  setUrlStrategy(PathUrlStrategy());
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<UserCubit>(
          create: (_) => UserCubit(UserRepositoryImpl(UserRemoteDatasource())),
        ),
        BlocProvider<JobCubit>(
          create: (_) => JobCubit(JobRepositoryImpl(JobRemoteDatasource())),
        ),
        BlocProvider<CustomerCubit>(
          create: (_) =>
              CustomerCubit(CustomerRepositoryImpl(CustomerRemoteDatasource())),
        ),
        BlocProvider(
          create: (_) =>
              MechanicCubit(MechanicRepositoryImpl(MechanicRemoteDatasource())),
        ),
        BlocProvider(
          create: (_) => BillCubit(BillRepositoryImpl(BillRemoteDatasource())),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Hero Man",
      scrollBehavior: AppScrollBehavior(),
      routerConfig: appRouter,
    );
  }
}
