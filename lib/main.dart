import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'bloc/home/home_cubit.dart';
import 'core/network/tmdb_dio_client.dart';
import 'core/theme/reelplay_theme.dart';
import 'repository/tmdb_repository.dart';
import 'ui/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final repository = TmdbRepositoryImpl(TmdbDioClient());
  runApp(ReelPlayApp(repository: repository));
}

class ReelPlayApp extends StatelessWidget {
  final TmdbRepository repository;

  const ReelPlayApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TmdbRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => HomeCubit(repository)..loadHome(),
        child: MaterialApp(
          title: 'ReelPlay',
          debugShowCheckedModeBanner: false,
          theme: ReelPlayTheme.darkTheme,
          home: const MainShell(),
        ),
      ),
    );
  }
}
