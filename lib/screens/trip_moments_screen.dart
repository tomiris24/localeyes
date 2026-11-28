import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/location_service.dart';
import '../models/trip_moment.dart';
import '../state/moments_controller.dart';
import '../widgets/section_header.dart';

/// The trip diary: a photograph, where it was taken and a line about it.
///
/// Everything here is the phone's own hardware — the camera, the photo
/// library and the GPS — and nothing leaves the device: the picture is copied
/// into the app's folder and the entry is written to local storage, so the
/// diary also works on a mountain with no signal.
class TripMomentsScreen extends StatefulWidget {
  const TripMomentsScreen({super.key});

  @override
  State<TripMomentsScreen> createState() => _TripMomentsScreenState();
}

class _TripMomentsScreenState extends State<TripMomentsScreen> {
  static const LocationService _location = LocationService();

  final TextEditingController _caption = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  /// The photo being written up, already copied into the app's folder.
  File? _photo;
  Position? _position;
  DateTime? _takenAt;

  bool _locating = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------- camera

  /// Both buttons end up here. The picture is compressed by the picker
  /// itself — a 12 MP phone photo is ~4 MB, and the diary only ever shows it
  /// at screen size.
  Future<void> _pick(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;

    final File saved = await _keep(file);
    if (!mounted) return;

    setState(() {
      _photo = saved;
      _takenAt = DateTime.now();
    });

    // A photo without a place is half an entry, so the fix is taken straight
    // away; the traveller can still refuse and save the moment without one.
    if (_position == null) await _fetchLocation(silent: true);
  }

  /// Copies the picked file out of the picker's cache, which the system
  /// empties whenever it likes, into the app's own documents folder.
  Future<File> _keep(XFile file) async {
    final Directory root = await getApplicationDocumentsDirectory();
    final Directory folder = Directory('${root.path}/moments');
    await folder.create(recursive: true);

    final String name = '${DateTime.now().microsecondsSinceEpoch}'
        '${_extensionOf(file.path)}';
    return File(file.path).copy('${folder.path}/$name');
  }

  static String _extensionOf(String path) {
    final int dot = path.lastIndexOf('.');
    return dot < 0 ? '.jpg' : path.substring(dot).toLowerCase();
  }

  // -------------------------------------------------------------------- GPS

  /// [silent] is the automatic fix after a photo: a refusal there is not
  /// worth a red bar, the traveller never asked for it.
  Future<void> _fetchLocation({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final Position position = await _location.current();
      if (!mounted) return;
      setState(() {
        _position = position;
        _takenAt ??= DateTime.now();
      });
    } on LocationFailure catch (failure) {
      if (!mounted || silent) return;
      _showFailure(failure);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// A refused permission or a switched-off GPS is a message with a way out,
  /// never a crash.
  void _showFailure(LocationFailure failure) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(failure.message),
          action: failure.openSettings == SettingsTarget.none
              ? null
              : SnackBarAction(
                  label: 'SETTINGS',
                  textColor: Colors.white,
                  onPressed: () =>
                      _location.openSettingsFor(failure.openSettings),
                ),
        ),
      );
  }

  // ------------------------------------------------------------------- save

  Future<void> _save() async {
    final File? photo = _photo;
    if (photo == null) {
      _message('Take or pick a photo first.');
      return;
    }

    final Position? position = _position;
    await context.read<MomentsController>().add(
      TripMoment(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        photoPath: photo.path,
        caption: _caption.text.trim().isEmpty
            ? 'Untitled moment'
            : _caption.text.trim(),
        takenAt: _takenAt ?? DateTime.now(),
        latitude: position?.latitude,
        longitude: position?.longitude,
        accuracy: position?.accuracy,
      ),
    );
    if (!mounted) return;

    setState(() {
      _photo = null;
      _position = null;
      _takenAt = null;
      _caption.clear();
    });
    _message('Saved to your diary');
  }

  void _remove(TripMoment moment) {
    final MomentsController diary = context.read<MomentsController>();
    final int index = diary.moments.indexOf(moment);
    if (index < 0) return;

    diary.remove(moment.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${moment.caption} deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => diary.restore(moment, index),
          ),
        ),
      );
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final List<TripMoment> moments = context.watch<MomentsController>().moments;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Text('Trip moments'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              _preview(context),
              const SizedBox(height: AppSpacing.lg),
              _readings(context),
              const SizedBox(height: AppSpacing.lg),
              _sourceButtons(context),
              const SizedBox(height: AppSpacing.sm),
              _locationButton(context),
              const SizedBox(height: AppSpacing.lg),
              _captionField(context),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: AppSize.buttonLarge,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined, size: 19),
                  label: const Text('Save entry to diary'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Your diary',
                subtitle: moments.isEmpty
                    ? 'Nothing saved yet'
                    : '${moments.length} '
                          '${moments.length == 1 ? "moment" : "moments"}, '
                          'newest first',
              ),
              const SizedBox(height: AppSpacing.md),
              if (moments.isEmpty)
                _emptyDiary(context)
              else
                for (final TripMoment moment in moments) ...<Widget>[
                  _MomentRow(moment: moment, onDelete: () => _remove(moment)),
                  const SizedBox(height: AppSpacing.md),
                ],
            ],
          ),
        ),
      ),
    );
  }

  /// The photo being written up, or an invitation to take one.
  Widget _preview(BuildContext context) {
    final File? photo = _photo;

    return ClipRRect(
      borderRadius: AppRadius.cardAll,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: photo == null
            ? Container(
                color: context.palette.surfaceHigh,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 38,
                      color: context.palette.inkMuted,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No photo yet',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            : Image.file(photo, fit: BoxFit.cover),
      ),
    );
  }

  /// What the GPS last said, and when the photo was taken.
  Widget _readings(BuildContext context) {
    final Position? position = _position;
    final DateTime? takenAt = _takenAt;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Column(
        children: <Widget>[
          _reading(
            context,
            Icons.place_outlined,
            'Latitude',
            position == null ? '—' : position.latitude.toStringAsFixed(6),
          ),
          _reading(
            context,
            Icons.place_outlined,
            'Longitude',
            position == null ? '—' : position.longitude.toStringAsFixed(6),
          ),
          _reading(
            context,
            Icons.my_location_rounded,
            'Accuracy',
            position == null
                ? '—'
                : '± ${position.accuracy.toStringAsFixed(1)} m',
          ),
          _reading(
            context,
            Icons.schedule_rounded,
            'Timestamp',
            takenAt == null ? '—' : _stamp(takenAt),
          ),
        ],
      ),
    );
  }

  static String _stamp(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }

  Widget _reading(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 17, color: context.palette.brand),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(width: 86, child: Text(label, style: text.bodySmall)),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceButtons(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: AppSize.buttonMedium,
            child: OutlinedButton.icon(
              onPressed: () => _pick(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Take photo'),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: SizedBox(
            height: AppSize.buttonMedium,
            child: OutlinedButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Pick gallery'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _locationButton(BuildContext context) {
    return SizedBox(
      height: AppSize.buttonMedium,
      child: OutlinedButton.icon(
        // Disabled while a fix is in flight, so one tap cannot start three.
        onPressed: _locating ? null : _fetchLocation,
        icon: _locating
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.gps_fixed_rounded, size: 18),
        label: Text(_locating ? 'Finding you…' : 'Fetch current GPS location'),
      ),
    );
  }

  Widget _captionField(BuildContext context) {
    return TextField(
      controller: _caption,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Caption',
        hintText: 'Campus quad at Narxoz',
        prefixIcon: Icon(Icons.edit_outlined),
      ),
    );
  }

  Widget _emptyDiary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.palette.surfaceHigh,
        borderRadius: AppRadius.cardAll,
      ),
      child: Text(
        'Take a photo on a tour, fetch the coordinates and save it — the '
        'entry stays on this phone.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// One saved moment: the thumbnail, the caption, where and when.
class _MomentRow extends StatelessWidget {
  const _MomentRow({required this.moment, required this.onDelete});

  final TripMoment moment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 68,
              height: 68,
              child: Image.file(
                File(moment.photoPath),
                fit: BoxFit.cover,
                // The photograph can be gone — deleted from the phone, or
                // restored from a backup without the file. The entry is still
                // worth showing.
                errorBuilder: (BuildContext context, _, _) => ColoredBox(
                  color: context.palette.surfaceHigh,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: context.palette.inkMuted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  moment.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  moment.coordinatesLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
                Text(
                  '${moment.timeLabel} · ${moment.accuracyLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete ${moment.caption}',
            icon: Icon(
              Icons.delete_outline_rounded,
              color: context.palette.inkMuted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
