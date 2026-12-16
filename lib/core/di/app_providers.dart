import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/get_current_profile.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/scanner/data/datasources/sku_lookup_remote_datasource.dart';
import '../../features/scanner/data/repositories/scanner_repository_impl.dart';
import '../../features/scanner/domain/usecases/find_barang_by_sku.dart';
import '../config/supabase_config.dart';

List<SingleChildWidget> buildAppProviders() {
  final authDataSource = AuthRemoteDataSourceImpl();
  final authRepository = AuthRepositoryImpl(authDataSource);

  return <SingleChildWidget>[
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(
        signInUseCase: SignIn(authRepository),
        signOutUseCase: SignOut(authRepository),
        getCurrentProfileUseCase: GetCurrentProfile(authRepository),
        watchAuthStateUseCase: WatchAuthState(authRepository),
      )..initialize(),
    ),
    Provider<FindBarangBySku>(
      create: (_) => FindBarangBySku(
        ScannerRepositoryImpl(
          SkuLookupRemoteDataSourceImpl(SupabaseConfig.client),
        ),
      ),
    ),
  ];
}
