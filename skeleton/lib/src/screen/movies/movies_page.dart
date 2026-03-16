import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shimmer/shimmer.dart';

import '../../bloc/movies/movies_cubit.dart';
import '../../bloc/movies/popular_movies_cubit.dart';
import '../../common/app_localizations.dart';
import '../../bloc/movies/movies_state.dart';
import '../../common/themoviedb_constants.dart';
import '../../models/view/movie/movie_view_model.dart';
import 'movie_detail_page.dart';

// ── design tokens ────────────────────────────────────────────────
const _kGradientTop = Color(0xFF7C3AED);
const _kGradientBot = Color(0xFF0F0E1E);
const _kCardBg = Color(0xFF1C1A2E);
const _kSearchBg = Color(0xFF1C1A2E);
const _kPill = Color(0xFFE91E8C);

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  MovieCategory _selectedCategory = MovieCategory.nowPlaying;

  @override
  void initState() {
    super.initState();
    context.read<MoviesCubit>().loadNowPlayingMovies();
    context.read<PopularMoviesCubit>().loadPopularMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.55, 1.0],
            colors: [_kGradientTop, Color(0xFF2E0072), _kGradientBot],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 28),
                _buildSectionTitle(tr('movies.section_popular')),
                const SizedBox(height: 16),
                _buildPopularSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── header content ─────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreetingRow(),
          const SizedBox(height: 18),
          _buildSearchBar(),
          const SizedBox(height: 18),
          _buildCategoryTabs(),
          const SizedBox(height: 20),
          _buildFeaturedSection(),
        ],
      ),
    );
  }

  Widget _buildGreetingRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            tr('movies.greeting'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(width: 12),
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white24,
          child: const Icon(Iconsax.user, color: Colors.white, size: 22),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _kSearchBg,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tr('search.hint_movie'),
              style: const TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ),
          const Icon(Iconsax.search_normal, color: Colors.white38, size: 20),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: MovieCategory.values.map((cat) {
          final selected = cat == _selectedCategory;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = cat);
              context.read<MoviesCubit>().loadMoviesByCategory(cat);
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: selected
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: _kPill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tr(cat.localizationKey),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        tr(cat.localizationKey),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── featured carousel (changes with selected tab) ─────────────

  Widget _buildFeaturedSection() {
    return BlocBuilder<MoviesCubit, MoviesState>(
      builder: (context, state) {
        return state.maybeWhen(
          loading: () => _buildHorizontalShimmer(height: 200, width: 134),
          loaded: (movies, _, __, ___) =>
              _buildHorizontalCarousel(movies, height: 200),
          paginationLoading: (movies, _) =>
              _buildHorizontalCarousel(movies, height: 200),
          error: (msg) => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(msg,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ),
          orElse: () => _buildHorizontalShimmer(height: 200, width: 134),
        );
      },
    );
  }

  // ── popular section (always popular movies) ───────────────────

  Widget _buildPopularSection() {
    return BlocBuilder<PopularMoviesCubit, MoviesState>(
      builder: (context, state) {
        return state.maybeWhen(
          loading: () => _buildHorizontalShimmer(height: 175, width: 117),
          loaded: (movies, _, __, ___) =>
              _buildHorizontalCarousel(movies, height: 175),
          paginationLoading: (movies, _) =>
              _buildHorizontalCarousel(movies, height: 175),
          error: (_) => const SizedBox.shrink(),
          orElse: () => _buildHorizontalShimmer(height: 175, width: 117),
        );
      },
    );
  }

  // ── shared widgets ─────────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildHorizontalCarousel(
    List<MovieViewModel> movies, {
    required double height,
  }) {
    if (movies.isEmpty) return const SizedBox.shrink();
    final visible = movies.take(15).toList();
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _buildPosterCard(visible[index], height: height),
          );
        },
      ),
    );
  }

  Widget _buildPosterCard(MovieViewModel movie, {required double height}) {
    final width = height * 0.67;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailTabPage(movieId: movie.id),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: width,
          height: height,
          child: movie.posterPath != null
              ? CachedNetworkImage(
                  imageUrl: movie.getPosterUrl(size: 'w342')!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: _kCardBg),
                  errorWidget: (_, __, ___) => Container(
                    color: _kCardBg,
                    child: const Icon(Iconsax.image,
                        color: Colors.white24, size: 32),
                  ),
                )
              : Container(
                  color: _kCardBg,
                  child: const Icon(Iconsax.image,
                      color: Colors.white24, size: 32),
                ),
        ),
      ),
    );
  }

  Widget _buildHorizontalShimmer(
      {required double height, required double width}) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 5,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Shimmer.fromColors(
            baseColor: _kCardBg,
            highlightColor: const Color(0xFF2E2B4A),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: width,
                height: height,
                color: _kCardBg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
