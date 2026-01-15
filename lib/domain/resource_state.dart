import 'package:cldadmin/domain/resource.dart';

class ResourcePaginationState {
  final List<Resource> resources;
  final String? nextCursor;
  final bool isLoadingMore;
  final bool hasMore;
  final String currentPath;

  const ResourcePaginationState({
    this.resources = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPath = '',
  });

  ResourcePaginationState copyWith({
    List<Resource>? resources,
    String? nextCursor,
    bool clearCursor = false,
    bool? isLoadingMore,
    bool? hasMore,
    String? currentPath,
  }) {
    return ResourcePaginationState(
      resources: resources ?? this.resources,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPath: currentPath ?? this.currentPath,
    );
  }

  static const empty = ResourcePaginationState();
}
