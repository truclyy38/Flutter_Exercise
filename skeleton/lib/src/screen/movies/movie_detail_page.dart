import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shimmer/shimmer.dart';

import '../../app_dependency.dart';
import '../../bloc/movies/movie_detail_cubit.dart';
import '../../bloc/movies/movie_detail_state.dart';
import '../../common/app_localizations.dart';
import '../../models/view/movie/movie_detail_view_model.dart';
import '../../models/view/movie/movie_view_model.dart';

// ── design tokens (same palette as MoviesPage) ───────────────────
const _kBg = Color(0xFF0F0E1E);
const _kCardBg = Color(0xFF1C1A2E);
const _kGradientTop = Color(0xFF7C3AED);
const _kPill = Color(0xFFE91E8C);
const _kStarColor = Color(0xFFFFC107);
const _kTextSub = Color(0xFFAAAAAA);

/// Wraps the detail page with its own BlocProvider
class MovieDetailTabPage extends StatelessWidget {
  final int movieId;

  const MovieDetailTabPage({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MovieDetailCubit>(
      create: (_) =>
          AppDependencies.injector.get<MovieDetailCubit>()
            ..loadMovieDetail(movieId),
      child: MovieDetailPage(movieId: movieId),
    );
  }
}

class MovieDetailPage extends StatelessWidget {
  final int movieId;

  const MovieDetailPage({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          return state.maybeWhen(
            loading: () => _buildLoadingScaffold(context),
            loaded: (detail) => _buildDetail(context, detail),
            error: (msg) => _buildError(context, msg),
            orElse: () => _buildLoadingScaffold(context),
          );
        },
      ),
    );
  }

  // ── loading skeleton ────────────────────────────────────────────

  Widget _buildLoadingScaffold(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: _kBg,
          expandedHeight: 340,
          pinned: true,
          leading: _backButton(context),
          flexibleSpace: FlexibleSpaceBar(
            background: Shimmer.fromColors(
              baseColor: _kCardBg,
              highlightColor: const Color(0xFF2E2B4A),
              child: Container(color: _kCardBg),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Shimmer.fromColors(
            baseColor: _kCardBg,
            highlightColor: const Color(0xFF2E2B4A),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _shimmerBox(double.infinity, 22),
                  const SizedBox(height: 8),
                  _shimmerBox(160, 16),
                  const SizedBox(height: 16),
                  _shimmerBox(double.infinity, 16),
                  const SizedBox(height: 6),
                  _shimmerBox(double.infinity, 16),
                  const SizedBox(height: 6),
                  _shimmerBox(200, 16),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _shimmerBox(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _kCardBg,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  // ── error state ─────────────────────────────────────────────────

  Widget _buildError(BuildContext context, String message) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: _kBg,
          pinned: true,
          leading: _backButton(context),
        ),
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.warning_2, color: _kPill, size: 56),
                  const SizedBox(height: 16),
                  Text(
                    tr('movies.detail_error'),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: const TextStyle(color: _kTextSub, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kGradientTop,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => context
                        .read<MovieDetailCubit>()
                        .loadMovieDetail(movieId),
                    child: Text(
                      tr('movies.retry'),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── main detail content ─────────────────────────────────────────
  // Layout order: backdrop(title) → rating+meta → overview → cast → genres → recommendations

  Widget _buildDetail(BuildContext context, MovieDetailViewModel detail) {
    return CustomScrollView(
      slivers: [
        _buildBackdropAppBar(context, detail),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock(detail),
              const SizedBox(height: 24),
              _buildOverview(detail),
              const SizedBox(height: 24),
              if (detail.cast.isNotEmpty) ...[
                _buildCastSection(detail),
                const SizedBox(height: 24),
              ],
              if (detail.genres.isNotEmpty) ...[
                _buildGenres(detail),
                const SizedBox(height: 24),
              ],
              if (detail.recommendations.isNotEmpty) ...[
                _buildRecommendationsSection(context, detail),
                const SizedBox(height: 32),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── backdrop app bar — title overlaid at the bottom ─────────────

  SliverAppBar _buildBackdropAppBar(
      BuildContext context, MovieDetailViewModel detail) {
    return SliverAppBar(
      backgroundColor: _kBg,
      expandedHeight: 340,
      pinned: true,
      automaticallyImplyLeading: false,
      // collapsed title (visible only when scrolled)
      title: Text(
        detail.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: _backButton(context),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Movie backdrop image
            detail.backdropPath != null
                ? CachedNetworkImage(
                    imageUrl: detail.getBackdropUrl(size: 'w780')!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: _kCardBg),
                    errorWidget: (_, __, ___) => Container(color: _kCardBg),
                  )
                : Container(color: _kCardBg),
            // Gradient: transparent at top, solid at bottom
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54, _kBg],
                  stops: [0.3, 0.7, 1.0],
                ),
              ),
            ),
            // Title + tagline anchored at bottom-left
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    detail.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.black87,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  if (detail.tagline != null && detail.tagline!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '"${detail.tagline}"',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── rating + meta block (no poster) ────────────────────────────

  Widget _buildInfoBlock(MovieDetailViewModel detail) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRatingRow(detail),
          const SizedBox(height: 8),
          _buildMetaRow(detail),
        ],
      ),
    );
  }

  Widget _buildRatingRow(MovieDetailViewModel detail) {
    final stars = (detail.voteAverage / 2).clamp(0.0, 5.0);
    return Row(
      children: [
        ...List.generate(5, (i) {
          if (i < stars.floor()) {
            return const Icon(Icons.star, color: _kStarColor, size: 18);
          } else if (i < stars) {
            return const Icon(Icons.star_half, color: _kStarColor, size: 18);
          } else {
            return const Icon(Icons.star_border, color: _kStarColor, size: 18);
          }
        }),
        const SizedBox(width: 8),
        Text(
          detail.ratingFormatted,
          style: const TextStyle(
            color: _kStarColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (detail.voteCount != null) ...[
          const SizedBox(width: 6),
          Text(
            '(${_formatCount(detail.voteCount!)} ${tr('movies.detail_votes')})',
            style: const TextStyle(color: _kTextSub, fontSize: 13),
          ),
        ],
      ],
    );
  }

  Widget _buildMetaRow(MovieDetailViewModel detail) {
    final parts = <String>[];
    if (detail.releaseYear != null) parts.add(detail.releaseYear!);
    if (detail.runtimeFormatted != null) parts.add(detail.runtimeFormatted!);
    if (detail.status != null) parts.add(detail.status!);

    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: parts
          .map((p) => Text(
                p,
                style: const TextStyle(color: _kTextSub, fontSize: 14),
              ))
          .toList(),
    );
  }

  // ── overview ─────────────────────────────────────────────────────

  Widget _buildOverview(MovieDetailViewModel detail) {
    final text = (detail.overview?.isNotEmpty ?? false)
        ? detail.overview!
        : tr('movies.detail_no_overview');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('movies.detail_overview'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── cast ─────────────────────────────────────────────────────────

  Widget _buildCastSection(MovieDetailViewModel detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            tr('movies.detail_top_cast'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: detail.cast.length,
            itemBuilder: (context, index) {
              final member = detail.cast[index];
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: _buildCastCard(member),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCastCard(CastMemberViewModel member) {
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: SizedBox(
              width: 72,
              height: 72,
              child: member.profilePath != null
                  ? CachedNetworkImage(
                      imageUrl: member.getProfileUrl()!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: _kCardBg),
                      errorWidget: (_, __, ___) => _defaultAvatar(),
                    )
                  : _defaultAvatar(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            member.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (member.character != null && member.character!.isNotEmpty)
            Text(
              member.character!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _kTextSub, fontSize: 10),
            ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: _kCardBg,
      alignment: Alignment.center,
      child: const Icon(Iconsax.user, color: Colors.white38, size: 28),
    );
  }

  // ── genres ──────────────────────────────────────────────────────

  Widget _buildGenres(MovieDetailViewModel detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('movies.detail_categories'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: detail.genres
                .map((g) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _kCardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        g.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ── recommendations ──────────────────────────────────────────────

  Widget _buildRecommendationsSection(
      BuildContext context, MovieDetailViewModel detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            tr('movies.detail_recommendations'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: detail.recommendations.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildRecommendationCard(
                    context, detail.recommendations[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(BuildContext context, MovieViewModel movie) {
    const width = 120.0;
    const height = 180.0;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailTabPage(movieId: movie.id),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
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
                        color: Colors.white24, size: 28),
                  ),
                )
              : Container(
                  color: _kCardBg,
                  child: const Icon(Iconsax.image,
                      color: Colors.white24, size: 28),
                ),
        ),
      ),
    );
  }

  // ── helpers ──────────────────────────────────────────────────────

  Widget _backButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Iconsax.arrow_left, color: Colors.white, size: 22),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
