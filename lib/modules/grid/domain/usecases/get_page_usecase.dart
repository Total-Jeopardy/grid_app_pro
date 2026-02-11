import '../../data/grid_page_data.dart';
import '../grid_repository.dart';
import '../grid_validators.dart';

class GetPageUseCase {
  GetPageUseCase(this._repository);

  final GridRepository _repository;

  GridPageData call(int pageIndex) {
    validatePageIndex(pageIndex);
    return _repository.getPage(pageIndex);
  }
}
