import '../../data/search_query.dart';
import '../../data/search_result.dart';
import '../grid_repository.dart';
import '../grid_validators.dart';

class RunSearchUseCase {
  RunSearchUseCase(this._repository);

  final GridRepository _repository;

  List<SearchResult> call({
    required int pageIndex,
    required SearchQuery query,
  }) {
    validatePageIndex(pageIndex);
    validateSearchQuery(query);
    return _repository.searchPage(pageIndex: pageIndex, query: query);
  }
}
