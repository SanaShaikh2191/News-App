import 'package:news_app/models/news_channel_headlines_model.dart';
import 'package:news_app/repository/news_repo.dart';

class NewsViewModel {
  final _rep = NewsRepo();

  Future<NewsChannelHeadlinesModel> fetchNewsChannelHeadlinesApis() async {
    final response = await _rep.fetchNewsChannelHeadlinesApis();
    return response;
  }
}
