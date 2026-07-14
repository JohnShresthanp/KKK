import 'package:flutter_frontend/features/feed/data/datasource/feed_remote_datasource.dart';
import 'package:flutter_frontend/features/lists/data/datasource/list_remote_datasource.dart';
import 'package:flutter_frontend/shared/models/activity_model.dart';
import 'package:flutter_frontend/shared/models/list_model.dart';

class FeedRepositoryImpl {
  final FeedRemoteDataSource _remoteDataSource = FeedRemoteDataSource();
  final ListRemoteDataSource _listRemoteDataSource = ListRemoteDataSource();

  Future<List<ActivityModel>> getFeed() async {
    final data = await _remoteDataSource.getFeed();
    return data.map((e) => ActivityModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ListModel>> getCuratedLists() async {
    final data = await _listRemoteDataSource.getCuratedLists();
    return data.map((e) => ListModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
