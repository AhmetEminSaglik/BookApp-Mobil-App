import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_book_app/cubit/BookAddRemoveCubit.dart';
import 'package:flutter_book_app/cubit/FollowerRemoveCubit.dart';
import 'package:flutter_book_app/cubit/FollowingRemoveCubit.dart';
import 'package:flutter_book_app/cubit/MyBookReadScreenCubit.dart';
import 'package:flutter_book_app/cubit/UserBookActionCubit.dart';
import 'package:flutter_book_app/cubit/login/LoginCubit.dart';
import 'package:flutter_book_app/cubit/recommendedbook/BookCubit.dart';
import 'package:flutter_book_app/httprequest/ApiClient.dart';
import 'package:flutter_book_app/pages/LoginScreen.dart';
import 'package:flutter_book_app/util/ResponsiveDesign.dart';

import 'cubit/ConnectionsValueCubit.dart';
import 'cubit/UserFollowCubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppLanguage();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    ResponsiveDesign(mediaQueryData: MediaQuery.of(context));
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => LoginCubit()),
          BlocProvider(create: (context) => BookCubit()),
          BlocProvider(create: (context) => UserBookActionCubit(false)),
          BlocProvider(create: (context) => BookAddRemoveCubit()),
          BlocProvider(create: (context) => MyReadBookScreenCubit()),
          BlocProvider(create: (context) => FollowerRemoveCubit()),
          BlocProvider(create: (context) => FollowingRemoveCubit()),
          BlocProvider(create: (context) => UserFollowProcessCubit()),
          BlocProvider(create: (context) => ConnectionsValueCubit()),
        ],
        child: MaterialApp(
          navigatorKey: ApiClient.navigatorKey,
          scaffoldMessengerKey: ApiClient.messengerKey,
          theme: ThemeData(fontFamily: 'Lato'),
          debugShowCheckedModeBanner: false,
          home: const LoginScreen(),
        ));
  }
}
