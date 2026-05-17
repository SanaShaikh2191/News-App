import 'package:news_app/models/categories_news_model.dart';
import 'package:news_app/models/news_channel_headlines_model.dart';
import 'package:news_app/repository/news_repo.dart';

class NewsViewModel {
  final _rep = NewsRepo();

  Future<NewsChannelHeadlinesModel> fetchNewsChannelHeadlinesApis(
    String channelName,
  ) async {
    final response = await _rep.fetchNewsChannelHeadlinesApis(channelName);
    return response;
  }

  Future<CategoriesNewsModel> fetchCategoriesNewsApis(String category) async {
    final response = await _rep.fetchCategoriesNewsApis(category);
    return response;
  }
}
