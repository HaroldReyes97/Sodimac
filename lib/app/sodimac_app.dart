import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local/app_database.dart';
import '../data/repositories/cart_repository_impl.dart';
import '../data/repositories/product_search_repository_impl.dart';
import '../data/remote/search_remote_data_source.dart';
import '../features/home/bloc/home_bloc.dart';
import '../features/home/view/home_page.dart';

class SodimacApp extends StatelessWidget {
  const SodimacApp({super.key, required this.dio, required this.database});

  final Dio dio;
  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    final searchRemote = SearchRemoteDataSource(dio: dio);
    final productRepo = ProductSearchRepositoryImpl(remote: searchRemote);
    final cartRepo = CartRepositoryImpl(database: database);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sodimac',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE30613)),
        useMaterial3: true,
      ),
      home: RepositoryProvider.value(
        value: database,
        child: BlocProvider(
          create: (_) => HomeBloc(
            productSearchRepository: productRepo,
            cartRepository: cartRepo,
          ),
          child: const HomePage(),
        ),
      ),
    );
  }
}
