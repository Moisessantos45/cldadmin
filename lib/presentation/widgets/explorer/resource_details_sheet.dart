import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/domain/resource.dart';
import 'package:cldadmin/presentation/widgets/custom_chip.dart';
import 'package:cldadmin/presentation/widgets/action_elevated_button.dart';

class ResourceDetailsSheet extends StatelessWidget {
  final Resource item;

  const ResourceDetailsSheet({super.key, required this.item});

  static void show({
    required BuildContext context,
    required Resource item,
    String? format,
    double? quality,
    String? compress,
    String? cropMode,
    bool? isRemoveBackground,
    TextEditingController? width,
    TextEditingController? height,
    required Function(bool) onRemove,
    required Function(double) onChange,
    required Function(String) onFormat,
    required Function(String) onCompress,
    required Function(String) onCropMode,
    required VoidCallback onClose,
    required VoidCallback onConfirm,
  }) {
    String localFormat = format ?? 'jpg';
    double localQuality = quality ?? 100;
    String localCompress = compress ?? 'good';
    String localCropMode = cropMode ?? 'fill';
    bool localIsRemoveBackground = isRemoveBackground ?? false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: AppColor.darkGray,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: ResourceDetailsSheet._content(
              item: item,
              scrollController: scrollController,
              format: localFormat,
              quality: localQuality,
              compress: localCompress,
              cropMode: localCropMode,
              isRemoveBackground: localIsRemoveBackground,
              width: width,
              height: height,
              onRemove: (value) {
                setModalState(() => localIsRemoveBackground = value);
                onRemove(value);
              },
              onChange: (value) {
                setModalState(() => localQuality = value);
                onChange(value);
              },
              onCompress: (value) {
                setModalState(() => localCompress = value);
                onCompress(value);
              },
              onFormat: (value) {
                setModalState(() => localFormat = value);
                onFormat(value);
              },
              onCropMode: (value) {
                setModalState(() => localCropMode = value);
                onCropMode(value);
              },
              onClose: () {
                onClose();
                Navigator.pop(context);
              },
              onConfirm: () {
                onConfirm();
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
    );
  }

  static Widget _content({
    required Resource item,
    required ScrollController scrollController,
    String? format,
    double? quality,
    String? compress,
    String? cropMode,
    bool? isRemoveBackground,
    TextEditingController? width,
    TextEditingController? height,
    required Function(bool) onRemove,
    required Function(double) onChange,
    required Function(String) onFormat,
    required Function(String) onCompress,
    required Function(String) onCropMode,
    required VoidCallback onClose,
    required VoidCallback onConfirm,
  }) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.white.withAlpha(60),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: AppColor.white),
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Resource Details',
            style: TextStyle(
              color: AppColor.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _DetailRow(label: 'Name', value: item.name),
          _DetailRow(label: 'Format', value: item.format),
          _DetailRow(label: 'Path', value: item.path),
          const SizedBox(height: 20),
          Slider(
            activeColor: AppColor.accentBlue,
            inactiveColor: AppColor.darkGray,
            value: quality ?? 100,
            min: 10,
            max: 100,
            divisions: 9,
            label: quality?.toString() ?? '100',
            onChanged: onChange,
          ),
          const SizedBox(height: 20),
          _OptionsFormat(selected: format, onChanged: onFormat),
          const SizedBox(height: 20),
          _OptionsCropMode(selected: cropMode, onChanged: onCropMode),
          const SizedBox(height: 20),
          _OptionResize(width: width, height: height),
          const SizedBox(height: 20),
          _OptionQuality(value: compress, onChanged: onCompress),
          const SizedBox(height: 30),
          SwitchListTile(
            title: const Text(
              'Remove Background',
              style: TextStyle(
                color: AppColor.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text(
              "It only works with a premium account.",
              style: TextStyle(color: AppColor.white, fontSize: 14),
            ),
            value: isRemoveBackground ?? false,
            onChanged: onRemove,
            activeColor: AppColor.accentBlue,
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: CustomElevatedButton(
              isLandscape: false,
              icon: Icons.check,
              label: 'Confirm',
              isPrimary: true,
              onPressed: onConfirm,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColor.white.withAlpha(150),
              fontSize: 14,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsFormat extends StatelessWidget {
  final String? selected;
  final Function(String) onChanged;

  const _OptionsFormat({this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Transformation Options',
          style: TextStyle(
            color: AppColor.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: [
            CustomChip(label: 'PNG', selected: selected, onChanged: onChanged),
            CustomChip(label: 'JPEG', selected: selected, onChanged: onChanged),
            CustomChip(label: 'WEBP', selected: selected, onChanged: onChanged),
            CustomChip(label: 'AVIF', selected: selected, onChanged: onChanged),
            CustomChip(label: 'GIF', selected: selected, onChanged: onChanged),
          ],
        ),
      ],
    );
  }
}

class _OptionsCropMode extends StatelessWidget {
  final String? selected;
  final Function(String) onChanged;

  const _OptionsCropMode({this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Crop/Resize Mode',
          style: TextStyle(
            color: AppColor.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CustomChip(label: 'FILL', selected: selected, onChanged: onChanged),
            CustomChip(label: 'FIT', selected: selected, onChanged: onChanged),
            CustomChip(
              label: 'SCALE',
              selected: selected,
              onChanged: onChanged,
            ),
            CustomChip(label: 'CROP', selected: selected, onChanged: onChanged),
            CustomChip(
              label: 'THUMB',
              selected: selected,
              onChanged: onChanged,
            ),
            CustomChip(label: 'PAD', selected: selected, onChanged: onChanged),
            CustomChip(
              label: 'LIMIT',
              selected: selected,
              onChanged: onChanged,
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionResize extends StatelessWidget {
  final TextEditingController? width;
  final TextEditingController? height;

  const _OptionResize({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: TextField(
            controller: width,
            decoration: const InputDecoration(
              labelText: 'Width',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        const Icon(Icons.swap_horiz, color: AppColor.white),
        Expanded(
          child: TextField(
            controller: height,
            decoration: const InputDecoration(
              labelText: 'Height',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
        ),
      ],
    );
  }
}

class _OptionQuality extends StatelessWidget {
  final String? value;
  final Function(String) onChanged;

  const _OptionQuality({this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Wrap(
          spacing: 10,
          children: [
            CustomChip(label: 'LOW', selected: value, onChanged: onChanged),
            CustomChip(label: 'ECO', selected: value, onChanged: onChanged),
            CustomChip(label: 'GOOD', selected: value, onChanged: onChanged),
            CustomChip(label: 'BEST', selected: value, onChanged: onChanged),
          ],
        ),
      ],
    );
  }
}
