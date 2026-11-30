part of 'exclusive_ui.dart';

class _EmbyMovieDetailPage extends StatefulWidget {
  final EmbyAccount account;
  final String movieId;
  final EmbyItem seedMovie;

  const _EmbyMovieDetailPage({
    required this.account,
    required this.movieId,
    required this.seedMovie,
  });

  @override
  State<_EmbyMovieDetailPage> createState() => _EmbyMovieDetailPageState();
}
