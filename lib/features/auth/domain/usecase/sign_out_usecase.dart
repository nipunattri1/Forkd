import 'package:forkd/features/auth/domain/repositories/forkd_auth_repo.dart';
import 'package:fpdart/fpdart.dart';

class SignOutUseCase {
  const SignOutUseCase({required this.forkdAuthRepo});
  final ForkdAuthRepo forkdAuthRepo;

  Future<Either<Exception, void>> call() => forkdAuthRepo.signOut();
}
