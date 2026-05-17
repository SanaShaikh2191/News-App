import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:news_app/models/news_channel_headlines_model.dart';
import 'package:news_app/screens/categories_screen.dart';
import 'package:news_app/screens/news_details.dart';
import 'package:news_app/view_model/news_view_model.dart';

import '../models/categories_news_model.dart';

enum FilterList { bbcNews, cbcNews, abcNews, bbcSport }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NewsViewModel newsViewModel = NewsViewModel();

  FilterList? selectedMenu;
  String name = 'bbc-news';
  final format = DateFormat('MMMM dd,yyyy');
  @override
  Widget build(BuildContext context) {
    // Using MediaQuery.sizeOf is correct for performance
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CategoriesScreen()),
            );
          },
          icon: const Icon(Icons.apps_rounded, size: 30),
        ),
        title: Text(
          'News',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 24),
        ),
        actions: [
          PopupMenuButton<FilterList>(
            initialValue: selectedMenu,
            onSelected: (FilterList item) {
              setState(() {
                selectedMenu = item;

                // Update the 'name' based on the selection
                if (item == FilterList.bbcNews) {
                  name = 'bbc-news';
                } else if (item == FilterList.abcNews) {
                  name = 'abc-news';
                } else if (item == FilterList.cbcNews) {
                  name = 'cbc-news';
                } else if (item == FilterList.bbcSport) {
                  name = 'bbc-sport';
                }
              });
            },
            itemBuilder: (context) => <PopupMenuEntry<FilterList>>[
              PopupMenuItem<FilterList>(
                value: FilterList.bbcNews,
                child: Text('BBC News'),
              ),
              PopupMenuItem<FilterList>(
                value: FilterList.cbcNews,
                child: Text('CBC News'),
              ),
              PopupMenuItem<FilterList>(
                value: FilterList.abcNews,
                child: Text('ABC News'),
              ),
              PopupMenuItem<FilterList>(
                value: FilterList.bbcSport,
                child: Text('BBC Sport'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: height * .55,
            width: width,
            child: FutureBuilder<NewsChannelHeadlinesModel>(
              future: newsViewModel.fetchNewsChannelHeadlinesApis(name),
              builder: (context, snapshot) {
                // 1. Handle Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: SpinKitCircle(color: Colors.green[300], size: 50),
                  );
                }

                // 2.Handle Error
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                // 3. Handle Data safely
                // Extract articles to a local variableto avoid repeated null checks
                final articles = snapshot.data?.articles;

                if (articles == null || articles.isEmpty) {
                  return const Center(child: Text("No articles found"));
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    DateTime dateTime = DateTime.parse(
                      snapshot.data!.articles![index].publishedAt.toString(),
                    );

                    // Safety checkfor individual article
                    if (article == null) return const SizedBox();

                    return SizedBox(
                      // Changed from Container to SizedBox
                      width: width * .9,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NewsDetail(
                                    newsTitle: article.title.toString(),
                                    newsImage:
                                        article.urlToImage?.toString() ?? "",
                                    newsDate: article.publishedAt.toString(),
                                    author: article.author.toString(),
                                    description: article.description.toString(),
                                    content: article.content.toString(),
                                    source: article.source!.name.toString(),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              // FIX: Height must be equal or smaller than parent (0.55)
                              height: height * 0.5,
                              width: width * .9,
                              padding: EdgeInsets.only(
                                left:
                                    width *
                                    .05, // Use width for horizontal padding
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: CachedNetworkImage(
                                  // Safe access to imageURL
                                  imageUrl:
                                      article.urlToImage?.toString() ?? "",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: SpinKitFadingCircle(
                                      color: Colors.amber,
                                      size: 50,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: Colors.grey[200],
                                        child: const Icon(
                                          Icons.error_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 30,
                            left: 35,
                            child: Card(
                              color: Colors.black54,
                              child: Container(
                                padding: EdgeInsets.all(width * .02),
                                alignment: Alignment.bottomCenter,
                                height: height * 0.2,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: width * 0.7,
                                      child: Text(
                                        article.title.toString(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 17,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Spacer(),
                                    SizedBox(
                                      width: width * 0.7,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            article.source!.name.toString(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            format.format(dateTime),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: FutureBuilder<CategoriesNewsModel>(
              future: newsViewModel.fetchCategoriesNewsApis('General'),
              builder: (context, snapshot) {
                // 1. Handle Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: SpinKitCircle(color: Colors.green[300], size: 50),
                  );
                }

                // 2.Handle Error
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                // 3. Handle Data safely
                // Extract articles to a local variableto avoid repeated null checks
                final articles = snapshot.data?.articles;

                if (articles == null || articles.isEmpty) {
                  return const Center(child: Text("No articles found"));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    DateTime dateTime = DateTime.parse(
                      snapshot.data!.articles![index].publishedAt.toString(),
                    );

                    // Safety checkfor individual article
                    if (article == null) return const SizedBox();

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 15.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: CachedNetworkImage(
                              // Safe access to imageURL
                              imageUrl: article.urlToImage?.toString() ?? "",
                              fit: BoxFit.cover,
                              height: height * .18,
                              width: width * .3,
                              placeholder: (context, url) => const Center(
                                child: SpinKitFadingCircle(
                                  color: Colors.amber,
                                  size: 50,
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: height * .18,
                            padding: EdgeInsets.only(left: 10),
                            child: Column(
                              children: [
                                Text(
                                  article.title.toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Spacer(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        article.source!.name.toString(),
                                        maxLines: 1, // Keep it on one line
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      format.format(dateTime),
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
