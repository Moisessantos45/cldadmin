import 'package:flutter/material.dart';
import 'package:cldadmin/domain/resource.dart';
import 'package:cldadmin/presentation/widgets/action_button.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomGridItem extends StatelessWidget {
  final bool isImage;
  final bool isSvg;
  final Resource item;
  final bool selected;
  final Function(String, bool) onTap;
  final Function(String) copyUrl;
  final VoidCallback? edit;
  final Function(bool) delete;
  final VoidCallback? onLongPress;

  const CustomGridItem({
    super.key,
    required this.isImage,
    required this.isSvg,
    required this.item,
    required this.selected,
    required this.onTap,
    required this.copyUrl,
    required this.delete,
    this.onLongPress,
    this.edit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!isImage) {
          onTap(item.path, true);
        } else {
          onTap(item.externalId, false);
        }
      },
      onLongPress: () {
        onLongPress?.call();
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isImage)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: !isSvg
                      ? Image.network(
                          item.externalId,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          cacheWidth: 260,
                          cacheHeight: 260,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey[400],
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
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
                          item.externalId,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                ),
              )
            else
              Positioned.fill(
                child: const Icon(Icons.folder, color: Colors.blue, size: 90),
              ),

            if (!selected)
              Positioned(
                bottom: 10,
                child: Text(
                  item.name,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            if (selected)
              Positioned.fill(
                child: InkWell(
                  onTap: () {
                    onTap("", false);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      alignment: Alignment.center,
                      color: Colors.black.withAlpha(150),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ActionButton(
                            icon: Icons.copy,
                            color: Colors.blue,
                            tooltip: 'Copiar URL',
                            onPressed: () => copyUrl(item.externalId),
                          ),
                          if (isImage)
                            ActionButton(
                              icon: Icons.edit,
                              color: Colors.orange,
                              tooltip: 'Editar',
                              onPressed: () => edit?.call(),
                            ),
                          ActionButton(
                            icon: Icons.delete,
                            color: Colors.red,
                            tooltip: 'Eliminar',
                            onPressed: () => delete(isImage),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
