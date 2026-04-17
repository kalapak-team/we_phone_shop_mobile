import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../core/di/injection_container.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/cart/presentation/bloc/cart_bloc.dart';
import '../features/home/presentation/bloc/home_bloc.dart';
import '../features/wishlist/presentation/bloc/wishlist_bloc.dart';
import '../features/profile/presentation/bloc/profile_bloc.dart';
import '../features/profile/presentation/bloc/profile_event.dart';
import '../features/home/presentation/bloc/home_event.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthBloc _authBloc;
  late final AuthRouterNotifier _authNotifier;
  late final GoRouterWrapper _routerWrapper;

  @override
  void initState() {
    super.initState();
    // Create AuthBloc once; the router and splash page share the same instance.
    _authBloc = sl<AuthBloc>();
    _authNotifier = AuthRouterNotifier(_authBloc.stream);
    _routerWrapper = GoRouterWrapper(createAppRouter(_authBloc, _authNotifier));
  }

  @override
  void dispose() {
    _authNotifier.dispose();
    _routerWrapper.router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider(create: (_) => sl<CartBloc>()),
        BlocProvider(create: (_) => sl<HomeBloc>()..add(HomeLoadRequested())),
        BlocProvider(create: (_) => sl<WishlistBloc>()),
        BlocProvider(
          create: (_) => sl<ProfileBloc>()..add(ProfileLoadRequested()),
        ),
      ],
      child: MaterialApp.router(
        title: 'We Phone Shop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        routerConfig: _routerWrapper.router,
      ),
    );
  }
}

/// Thin wrapper so [_AppState.dispose] can call [router.dispose] without
/// holding a raw [GoRouter] reference alongside [_routerWrapper].
class GoRouterWrapper {
  final GoRouter router;
  const GoRouterWrapper(this.router);
}
