import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/data/models/product_model.dart';
import '../../data/models/banner_model.dart';
import '../../data/models/category_model.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ApiClient apiClient;

  HomeBloc({required this.apiClient}) : super(HomeInitial()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeRefreshRequested>(_onLoad);
  }

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      final responses = await Future.wait([
        apiClient.get(ApiConstants.banners),
        apiClient.get(ApiConstants.categories),
        apiClient.get('${ApiConstants.products}?is_featured=1&per_page=10'),
        apiClient.get(
          '${ApiConstants.products}?sort_by=created_at&sort_dir=desc&per_page=10',
        ),
        apiClient.get(
          '${ApiConstants.products}?sort_by=sold_count&sort_dir=desc&per_page=10',
        ),
      ]);

      final banners =
          (responses[0].data['data'] as List?)
              ?.map((e) => BannerModel.fromJson(e))
              .toList() ??
          [];
      final categories =
          (responses[1].data['data'] as List?)
              ?.map((e) => CategoryModel.fromJson(e))
              .toList() ??
          [];
      final featured =
          (responses[2].data['data'] as List?)
              ?.map((e) => ProductModel.fromJson(e))
              .toList() ??
          [];
      final newArrivals =
          (responses[3].data['data'] as List?)
              ?.map((e) => ProductModel.fromJson(e))
              .toList() ??
          [];
      final bestSellers =
          (responses[4].data['data'] as List?)
              ?.map((e) => ProductModel.fromJson(e))
              .toList() ??
          [];

      emit(
        HomeLoaded(
          banners: banners,
          categories: categories,
          featuredProducts: featured,
          newArrivals: newArrivals,
          bestSellers: bestSellers,
        ),
      );
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }
}
