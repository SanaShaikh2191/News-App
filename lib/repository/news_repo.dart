import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:news_app/models/categories_news_model.dart';
import 'package:news_app/models/news_channel_headlines_model.dart';

class NewsRepo {
  Future<NewsChannelHeadlinesModel> fetchNewsChannelHeadlinesApis(
    String channelName,
  ) async {
    final response = await http.get(
      Uri.parse(
        'https://newsapi.org/v2/top-headlines?sources=$channelName&apiKey=01de36bbe8b94fc790ac3b9cdf5da538',
      ),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body.toString());
      return NewsChannelHeadlinesModel.fromJson(body);
    }
    throw Exception('error for $channelName');
  }

  Future<CategoriesNewsModel> fetchCategoriesNewsApis(String category) async {
    final response = await http.get(
      Uri.parse(
        'https://newsapi.org/v2/everything?q=$category&apiKey=01de36bbe8b94fc790ac3b9cdf5da538',
      ),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body.toString());
      return CategoriesNewsModel.fromJson(body);
    }
    throw Exception('error for $category');
  }
}
