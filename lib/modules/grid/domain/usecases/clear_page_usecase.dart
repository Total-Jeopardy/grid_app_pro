import '../grid_repository.dart';
import '../grid_validators.dart';

class ClearPageUseCase {
  ClearPageUseCase(this._repository);

  final GridRepository _repository;

  void call(int pageIndex) {
    validatePageIndex(pageIndex);
    _repository.clearPage(pageIndex);
  }
}
