import 'package:cldadmin/domain/resource.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cldadmin/config/utils/cloudinary_url_builder.dart';
import 'package:cldadmin/presentation/provider/folder_notifier.dart';
import 'package:cldadmin/presentation/provider/resource_notifier.dart';
import 'package:cldadmin/presentation/widgets/widgets.dart';
import 'package:cldadmin/presentation/widgets/explorer/explorer.dart';
import 'package:cldadmin/config/utils/snackbar_helper.dart';
import 'package:cldadmin/config/app_color.dart';

class ExplorerScreen extends ConsumerStatefulWidget {
  const ExplorerScreen({super.key});

  @override
  ConsumerState<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends ConsumerState<ExplorerScreen> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  TextEditingController folderController = TextEditingController();
  TextEditingController? width = TextEditingController();
  TextEditingController? height = TextEditingController();
  String path = '';
  int indexSelected = -1;
  String? format;
  double? quality;
  String? compress;
  String? cropMode;
  bool? isRemoveBackground;

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(resourceNotifierProvider.notifier).loadMore();
    }
  }

  void structPathFolder(String pathFolder) {
    setState(() {
      path = pathFolder;
    });
    getFolders();
  }

  Future<void> getFolders() async {
    final folderProvider = ref.read(folderNotifierProvider.notifier);
    final resourceProvider = ref.read(resourceNotifierProvider.notifier);
    await Future.wait([
      folderProvider.loadFolders(path),
      resourceProvider.getResource(path),
    ]);
  }

  void copyUrl(String url) {
    Clipboard.setData(ClipboardData(text: url));
    showGlobalSnackBar('URL copied to clipboard');
  }

  List<String> _getPathSegments() {
    if (path.isEmpty) return [];
    return path.split('/');
  }

  void _navigateToPathIndex(int index) {
    final segments = _getPathSegments();
    if (index < 0) {
      structPathFolder('');
    } else {
      final newPath = segments.sublist(0, index + 1).join('/');
      structPathFolder(newPath);
    }
  }

  void _handleBack() {
    final lastSlashIndex = path.lastIndexOf('/');
    setState(() {
      path = lastSlashIndex == -1 ? '' : path.substring(0, lastSlashIndex);
    });
    getFolders();
  }

  Future<void> uploadImage() async {
    final uploadProvider = ref.read(resourceNotifierProvider.notifier);
    await uploadProvider.uploadImage(path);
  }

  Future<void> uploadFolder() async {
    final newPath = path.replaceFirst('/', '');
    if (folderController.text.isEmpty) {
      showGlobalSnackBar("Folder name is required");
      return;
    }

    final uploadProvider = ref.read(folderNotifierProvider.notifier);
    await uploadProvider.uploadFolder(
      '$newPath/${folderController.text.trim()}',
    );
    folderController.clear();
  }

  Future<void> deleteFolder(String url) async {
    debugPrint("Deleting folder: $url");

    final uploadProvider = ref.read(folderNotifierProvider.notifier);
    await uploadProvider.deleteFolder(url);

    setState(() {
      indexSelected = -1;
    });
  }

  void transformUrl(String url) {
    final transformedUrl = buildCloudinaryUrl(
      originalUrl: url,
      format: format,
      quality: int.tryParse(quality.toString()) ?? 100,
      qualityAuto: compress,
      width: width != null ? int.tryParse(width!.text) : null,
      height: height != null ? int.tryParse(height!.text) : null,
      cropMode: cropMode,
      removeBackground: isRemoveBackground ?? false,
    );
    copyUrl(transformedUrl);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    folderController.dispose();
    width?.dispose();
    height?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final folderAsyncValue = ref.watch(folderNotifierProvider);
    final resourceState = ref.watch(resourceNotifierProvider);

    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth > constraints.maxHeight;
            final horizontalPadding = isLandscape
                ? constraints.maxWidth * 0.04
                : 20.0;

            return folderAsyncValue.when(
              data: (folders) {
                final images = resourceState.resources;
                final isLoadingMore = resourceState.isLoadingMore;
                final allItems = [...folders, ...images];

                if (allItems.isEmpty && isLoadingMore) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.accentBlue,
                      backgroundColor: Colors.transparent,
                    ),
                  );
                }

                return CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: isLandscape ? 12 : 20),
                            ExplorerHeader(isLandscape: isLandscape),
                            SizedBox(height: isLandscape ? 16 : 20),
                            ExplorerBreadcrumb(
                              segments: _getPathSegments(),
                              isLandscape: isLandscape,
                              onNavigate: _navigateToPathIndex,
                            ),
                            SizedBox(height: isLandscape ? 12 : 16),
                            _buildActionButtons(
                              isLandscape,
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                            SizedBox(height: isLandscape ? 12 : 16),
                          ],
                        ),
                      ),
                    ),
                    if (allItems.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ExplorerEmptyState(
                          isLandscape: isLandscape,
                          onUpload: uploadImage,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isLandscape ? 4 : 2,
                                crossAxisSpacing: isLandscape ? 10.0 : 12.0,
                                mainAxisSpacing: isLandscape ? 10.0 : 12.0,
                                childAspectRatio: isLandscape ? 1.4 : 1.1,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final item = allItems[index];
                            final isImage = item.format != 'folder';
                            final isSvg = item.format == "svg";

                            return CustomGridItem(
                              isImage: isImage,
                              isSvg: isSvg,
                              item: item,
                              onTap: (value, isFolder) {
                                if (isFolder) {
                                  structPathFolder(value);
                                } else if (isImage && value.trim().isNotEmpty) {
                                  openImage(
                                    context,
                                    item,
                                    isSvg,
                                    isLandscape,
                                    constraints.maxWidth,
                                    constraints.maxHeight,
                                  );
                                }
                                setState(() {
                                  indexSelected = -1;
                                });
                              },
                              copyUrl: copyUrl,
                              delete: (isImage) {
                                showCustomDialog(
                                  context: context,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Delete ${isImage ? "Image" : "Folder"}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Are you sure you want to delete this ${isImage ? "image" : "folder"}? This action cannot be undone.',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white70,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      if (!isImage)
                                        Text(
                                          'All contents within the folder will also be deleted.',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.white70,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text(
                                              'Cancel',
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                            onPressed: () {
                                              if (isImage) {
                                                deleteImage(item.path);
                                              } else {
                                                deleteFolder(item.path);
                                              }
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                              selected: index == indexSelected,
                              onLongPress: () {
                                setState(() {
                                  indexSelected = index;
                                });
                              },
                              edit: () {
                                if (!item.format.contains("svg") &&
                                    !isLandscape) {
                                  ResourceDetailsSheet.show(
                                    context: context,
                                    item: item,
                                    format: format,
                                    quality: quality,
                                    isRemoveBackground: isRemoveBackground,
                                    compress: compress,
                                    cropMode: cropMode,
                                    onCropMode: (value) {
                                      setState(() {
                                        cropMode = value;
                                      });
                                    },
                                    width: width,
                                    height: height,
                                    onRemove: (value) {
                                      setState(() {
                                        isRemoveBackground = value;
                                      });
                                    },
                                    onCompress: (value) {
                                      setState(() {
                                        compress = value;
                                      });
                                    },
                                    onFormat: (value) {
                                      setState(() {
                                        format = value;
                                      });
                                    },
                                    onChange: (value) {
                                      setState(() {
                                        quality = value;
                                      });
                                    },
                                    onClose: () {
                                      setState(() {
                                        indexSelected = -1;
                                        cropMode = null;
                                        format = null;
                                        quality = null;
                                        compress = null;
                                        isRemoveBackground = null;
                                        width?.clear();
                                        height?.clear();
                                      });
                                    },
                                    onConfirm: () {
                                      transformUrl(item.externalId);
                                    },
                                  );
                                }
                              },
                            );
                          }, childCount: allItems.length),
                        ),
                      ),

                    if (isLoadingMore && allItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColor.accentBlue,
                            ),
                          ),
                        ),
                      ),

                    SliverToBoxAdapter(
                      child: SizedBox(height: isLandscape ? 12 : 20),
                    ),
                  ],
                );
              },
              error: (error, stackTrace) => Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: ExplorerErrorState(
                  error: error.toString(),
                  isLandscape: isLandscape,
                  onRetry: getFolders,
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColor.accentBlue,
                  backgroundColor: Colors.transparent,
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomNavigator(),
    );
  }

  void openImage(
    BuildContext context,
    Resource item,
    bool isSvg,
    bool landscape,
    double screenWidth,
    double screenHeight,
  ) {
    final imageWidth = item.width ?? 1;
    final imageHeight = item.height ?? 1;
    final isPortraitImage = imageHeight > imageWidth;
    final aspectRatio = imageWidth / imageHeight;
    double modalWidth;
    double modalHeight;

    if (landscape) {
      if (isPortraitImage) {
        modalHeight = screenHeight * 0.7;
        modalWidth = modalHeight * aspectRatio;
        if (modalWidth > screenWidth * 0.6) {
          modalWidth = screenWidth * 0.6;
          modalHeight = modalWidth / aspectRatio;
        }
      } else {
        modalWidth = screenWidth * 0.5;
        modalHeight = modalWidth / aspectRatio;
        if (modalHeight > screenHeight * 0.7) {
          modalHeight = screenHeight * 0.7;
          modalWidth = modalHeight * aspectRatio;
        }
      }
    } else {
      if (isPortraitImage) {
        modalHeight = screenHeight * 0.5;
        modalWidth = modalHeight * aspectRatio;
        if (modalWidth > screenWidth * 0.9) {
          modalWidth = screenWidth * 0.9;
          modalHeight = modalWidth / aspectRatio;
        }
      } else {
        modalWidth = screenWidth * 0.9;
        modalHeight = modalWidth / aspectRatio;
        if (modalHeight > screenHeight * 0.4) {
          modalHeight = screenHeight * 0.4;
          modalWidth = modalHeight * aspectRatio;
        }
      }
    }

    final imageUrl = item.externalId;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColor.darkGray,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: EdgeInsets.symmetric(
          horizontal: landscape ? 40 : 20,
          vertical: landscape ? 20 : 40,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: modalWidth + 40, 
            maxHeight: modalHeight + 100,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isPortraitImage ? 'Portrait Image' : 'Landscape Image',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: modalWidth,
                  height: modalHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: !isSvg
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey[400],
                            ),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.accentBlue,
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          )
                        : SvgPicture.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${imageWidth.toInt()} × ${imageHeight.toInt()}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> deleteImage(String url) async {
    final uploadProvider = ref.read(resourceNotifierProvider.notifier);
    await uploadProvider.deleteImage(url);
    setState(() {
      indexSelected = -1;
    });
  }

  void _showCreateFolderDialog(
    bool isLandscape,
    double maxWidth,
    double? maxHeight,
  ) {
    folderController.clear();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColor.darkGray,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: EdgeInsets.symmetric(
          horizontal: isLandscape ? maxWidth * 0.25 : 24,
          vertical: isLandscape ? 12 : 24,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.create_new_folder,
                      color: AppColor.accentBlue,
                      size: isLandscape ? 20 : 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Create New Folder',
                      style: TextStyle(
                        fontSize: isLandscape ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isLandscape ? 12 : 16),
                TextField(
                  controller: folderController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Enter folder name',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: isLandscape ? 10 : 14,
                    ),
                    prefixIcon: Icon(
                      Icons.folder_outlined,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  onSubmitted: (_) {
                    _submitCreateFolder();
                  },
                ),
                SizedBox(height: isLandscape ? 12 : 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        folderController.clear();
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 10),
                    CustomElevatedButton(
                      isLandscape: isLandscape,
                      icon: Icons.create_new_folder,
                      label: "Create",
                      onPressed: _submitCreateFolder,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitCreateFolder() {
    if (folderController.text.trim().isEmpty) {
      showGlobalSnackBar("Folder name is required");
      return;
    }
    Navigator.of(context).pop();
    uploadFolder();
  }

  Widget _buildActionButtons(
    bool isLandscape,
    double maxWidth,
    double? maxHeight,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (path.isNotEmpty)
          CustomElevatedButton(
            isLandscape: isLandscape,
            icon: Icons.arrow_back,
            label: "Back",
            isPrimary: false,
            onPressed: _handleBack,
          )
        else
          const SizedBox.shrink(),
        Row(
          children: [
            CustomElevatedButton(
              isLandscape: isLandscape,
              icon: Icons.create_new_folder,
              label: "New Folder",
              isPrimary: false,
              onPressed: () =>
                  _showCreateFolderDialog(isLandscape, maxWidth, maxHeight),
            ),
            const SizedBox(width: 10),
            CustomElevatedButton(
              isLandscape: isLandscape,
              icon: Icons.cloud_upload,
              label: "Upload",
              onPressed: uploadImage,
            ),
          ],
        ),
      ],
    );
  }
}
