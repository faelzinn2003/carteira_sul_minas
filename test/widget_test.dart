import 'package:carteira_sul_minas/core/network/quote_service.dart';
import 'package:carteira_sul_minas/features/attachment/attachment_service.dart';
import 'package:carteira_sul_minas/features/auth/auth_repository.dart';
import 'package:carteira_sul_minas/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:carteira_sul_minas/features/portfolio/data/portfolio_local_cache.dart';
import 'package:carteira_sul_minas/features/portfolio/data/portfolio_remote_datasource.dart';
import 'package:carteira_sul_minas/features/portfolio/data/portfolio_repository.dart';
import 'package:carteira_sul_minas/features/portfolio/viewmodel/portfolio_viewmodel.dart';
import 'package:carteira_sul_minas/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renderiza tela inicial do aplicativo', (
    WidgetTester tester,
  ) async {
    final authVm = AuthViewModel(repository: AuthRepository());
    final portfolioVm = PortfolioViewModel(
      repository: PortfolioRepository(
        remote: PortfolioRemoteDataSource(),
        cache: PortfolioLocalCache(),
        quoteService: QuoteService(),
      ),
    );

    await tester.pumpWidget(
      CarteiraSulMinasApp(
        authViewModel: authVm,
        portfolioViewModel: portfolioVm,
        attachmentService: AttachmentService(),
      ),
    );

    expect(find.text('Carteira Sul-Minas'), findsOneWidget);
  });
}
