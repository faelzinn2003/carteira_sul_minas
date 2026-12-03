import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/network/quote_service.dart';
import 'features/attachment/attachment_service.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/view/login_page.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/portfolio/data/portfolio_local_cache.dart';
import 'features/portfolio/data/portfolio_remote_datasource.dart';
import 'features/portfolio/data/portfolio_repository.dart';
import 'features/portfolio/view/portfolio_page.dart';
import 'features/portfolio/viewmodel/portfolio_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  final authRepository = AuthRepository();
  final portfolioRepository = PortfolioRepository(
    remote: PortfolioRemoteDataSource(),
    cache: PortfolioLocalCache(),
    quoteService: QuoteService(),
  );
  final authViewModel = AuthViewModel(repository: authRepository);
  final portfolioViewModel = PortfolioViewModel(
    repository: portfolioRepository,
  );
  final attachmentService = AttachmentService();

  runApp(
    CarteiraSulMinasApp(
      authViewModel: authViewModel,
      portfolioViewModel: portfolioViewModel,
      attachmentService: attachmentService,
    ),
  );
}

class CarteiraSulMinasApp extends StatelessWidget {
  final AuthViewModel authViewModel;
  final PortfolioViewModel portfolioViewModel;
  final AttachmentService attachmentService;

  const CarteiraSulMinasApp({
    super.key,
    required this.authViewModel,
    required this.portfolioViewModel,
    required this.attachmentService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carteira Sul-Minas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: authViewModel,
        builder: (context, _) {
          final user = authViewModel.user;
          if (user == null) {
            return LoginPage(viewModel: authViewModel);
          }
          return PortfolioPage(
            uid: user.uid,
            viewModel: portfolioViewModel,
            authViewModel: authViewModel,
            attachmentService: attachmentService,
          );
        },
      ),
    );
  }
}
