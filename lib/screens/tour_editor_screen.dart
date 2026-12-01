import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/api_client.dart';
import '../data/localeyes_api.dart';
import '../models/guide.dart';
import '../models/review.dart';
import '../models/tour.dart';
import '../state/data_store.dart';
import '../widgets/section_header.dart';
import '../widgets/tag_chip.dart';
import '../widgets/tour_photo.dart';

/// The form a guide publishes a tour with, and edits it in afterwards.
///
/// It asks for exactly what the feed and the detail screen show — including
/// the honest facts travellers said they were missing: difficulty, walking
/// time, real group size and how good the guide's language actually is. The
/// guide block is not in the form: the server fills it from the account, so a
/// tour can never claim to be run by somebody else.
class TourEditorScreen extends StatefulWidget {
  const TourEditorScreen({super.key, this.tour});

  /// Null when publishing a new tour.
  final Tour? tour;

  bool get isEditing => tour != null;

  @override
  State<TourEditorScreen> createState() => _TourEditorScreenState();
}

class _TourEditorScreenState extends State<TourEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _title = TextEditingController(
    text: widget.tour?.title ?? '',
  );
  late final TextEditingController _area = TextEditingController(
    text: widget.tour?.area ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.tour == null
        ? ''
        : widget.tour!.pricePerPerson.toStringAsFixed(0),
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.tour?.duration ?? '',
  );
  late final TextEditingController _summary = TextEditingController(
    text: widget.tour?.summary ?? '',
  );
  late final TextEditingController _walking = TextEditingController(
    text: widget.tour?.facts.walkingTime ?? '',
  );
  late final TextEditingController _groupSize = TextEditingController(
    text: widget.tour?.facts.groupSize ?? '',
  );
  late final TextEditingController _language = TextEditingController(
    text: widget.tour?.facts.languageLevel ?? '',
  );
  late final TextEditingController _meeting = TextEditingController(
    text: widget.tour?.facts.meetingPoint ?? '',
  );
  final TextEditingController _date = TextEditingController();

  /// The photographs that ship with the app — a starting point when the
  /// guide has nothing of their own on this phone.
  static const List<String> _photos = <String>[
    'assets/images/kolsai.jpg',
    'assets/images/charyn.jpg',
    'assets/images/koktobe.jpg',
    'assets/images/medeu.jpg',
    'assets/images/shymbulak.jpg',
    'assets/images/bigalmaty.jpg',
    'assets/images/zenkov.jpg',
  ];

  static const List<String> _difficulties = <String>[
    'Easy',
    'Moderate',
    'Hard',
  ];

  late String _photo = widget.tour?.image ?? _photos.first;
  late String _category = widget.tour?.category ?? '';
  late String _difficulty =
      widget.tour?.facts.difficulty ?? _difficulties.first;
  late int _maxGuests = widget.tour?.maxGuests ?? 8;
  late List<String> _dates = List<String>.of(
    widget.tour?.availableDates ?? const <String>[],
  );

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  bool _busy = false;
  bool _uploading = false;
  String? _datesError;

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _title,
      _area,
      _price,
      _duration,
      _summary,
      _walking,
      _groupSize,
      _language,
      _meeting,
      _date,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> get _categories => DataStore.instance.categories
      .where((String category) => category != 'All')
      .toList();

  void _addDate() {
    final String text = _date.text.trim();
    if (text.isEmpty || _dates.contains(text)) return;
    setState(() {
      _dates = <String>[..._dates, text];
      _datesError = null;
      _date.clear();
    });
  }

  Future<void> _save() async {
    final bool fieldsAreValid = _formKey.currentState!.validate();
    setState(() {
      _autovalidate = AutovalidateMode.onUserInteraction;
      _datesError = _dates.isEmpty ? 'Add at least one date' : null;
    });
    if (!fieldsAreValid || _dates.isEmpty) return;

    final DataStore store = context.read<DataStore>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    setState(() => _busy = true);
    try {
      final Tour draft = _draft();
      final Tour saved = widget.isEditing
          ? await store.updateTour(draft)
          : await store.createTour(draft);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? '${saved.title} updated'
                : '${saved.title} is live',
          ),
        ),
      );
      navigator.pop(saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Tour _draft() {
    final Tour? existing = widget.tour;
    return Tour(
      id: existing?.id ?? '',
      ownerId: existing?.ownerId ?? '',
      title: _title.text.trim(),
      area: _area.text.trim(),
      image: _photo,
      imageCredit: existing?.imageCredit ?? '',
      category: _category,
      pricePerPerson: double.tryParse(_price.text.trim()) ?? 0,
      rating: existing?.rating ?? 0,
      reviewCount: existing?.reviewCount ?? 0,
      duration: _duration.text.trim(),
      tags: <String>[_difficulty, if (_maxGuests <= 6) 'Small group'],
      summary: _summary.text.trim(),
      included: existing?.included ?? const <String>[],
      route: existing?.route ?? const <RouteStop>[],
      facts: TourFacts(
        difficulty: _difficulty,
        walkingTime: _walking.text.trim(),
        groupSize: _groupSize.text.trim(),
        languageLevel: _language.text.trim(),
        meetingPoint: _meeting.text.trim(),
      ),
      guide: existing?.guide ?? _emptyGuide,
      reviews: existing?.reviews ?? const <Review>[],
      availableDates: _dates,
      maxGuests: _maxGuests,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_category.isEmpty && _categories.isNotEmpty) {
      _category = _categories.first;
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(widget.isEditing ? 'Edit tour' : 'New tour'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidate,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: <Widget>[
                const SectionHeader(
                  title: 'The tour',
                  subtitle: 'What a traveller sees first',
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _field('Title', 'Kolsai Lakes: slow hike'),
                  validator: (String? value) => (value ?? '').trim().length < 4
                      ? 'At least 4 characters'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                _photoPicker(),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _categories.contains(_category)
                      ? _category
                      : null,
                  isExpanded: true,
                  decoration: _field('Category', null),
                  items: <DropdownMenuItem<String>>[
                    for (final String category in _categories)
                      DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      ),
                  ],
                  onChanged: (String? value) =>
                      setState(() => _category = value ?? _category),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _area,
                  decoration: _field('Where', 'Kolsai, 300 km from Almaty'),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _field('Price per person, \$', '85'),
                        validator: (String? value) =>
                            (double.tryParse((value ?? '').trim()) ?? 0) <= 0
                            ? 'Set a price'
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _duration,
                        decoration: _field('How long', 'Full day · 11 h'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _summary,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _field(
                    'What happens on it',
                    'A full day in the valley at a calm, honest pace…',
                  ),
                  validator: (String? value) => (value ?? '').trim().length < 20
                      ? 'At least 20 characters'
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),

                const SectionHeader(
                  title: 'The honest facts',
                  subtitle: 'The things travellers have to ask for elsewhere',
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _difficulty,
                  isExpanded: true,
                  decoration: _field('Difficulty', null),
                  items: <DropdownMenuItem<String>>[
                    for (final String level in _difficulties)
                      DropdownMenuItem<String>(
                        value: level,
                        child: Text(level),
                      ),
                  ],
                  onChanged: (String? value) =>
                      setState(() => _difficulty = value ?? _difficulty),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _walking,
                  decoration: _field('Time on your feet', '4 h of walking'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _groupSize,
                  decoration: _field(
                    'Real group size',
                    'Usually 4, never more than 8',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _language,
                  decoration: _field(
                    'Your language level',
                    'EN fluent, RU / KZ native',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _meeting,
                  decoration: _field(
                    'Meeting point',
                    'Abai metro, surface exit',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _guestStepper(context),
                const SizedBox(height: AppSpacing.xl),

                const SectionHeader(
                  title: 'When you can run it',
                  subtitle: 'Travellers pick one of these dates',
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _date,
                        onFieldSubmitted: (_) => _addDate(),
                        decoration: _field('Add a date', 'Sat 29 Nov'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      height: AppSize.buttonLarge,
                      child: OutlinedButton(
                        onPressed: _addDate,
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
                if (_dates.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final String date in _dates)
                        InputChip(
                          label: Text(date),
                          onDeleted: () => setState(
                            () => _dates = _dates
                                .where((String d) => d != date)
                                .toList(),
                          ),
                          backgroundColor: context.palette.surfaceHigh,
                          side: BorderSide(color: context.palette.line),
                        ),
                    ],
                  ),
                ],
                if (_datesError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      _datesError!,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.palette.error),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),

                ElevatedButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.isEditing ? 'Save changes' : 'Publish tour',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Their own photograph, or one of the ones that ship with the app.
  Widget _photoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: AppRadius.cardAll,
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: TourPhoto(image: _photo),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _uploading ? null : _pickPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 19),
                label: Text(
                  _uploading ? 'Uploading…' : 'Upload your own photo',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _bundledPhotos(),
      ],
    );
  }

  Widget _bundledPhotos() {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final String photo = _photos[index];
          final bool selected = photo == _photo;
          return GestureDetector(
            onTap: () => setState(() => _photo = photo),
            child: Container(
              width: 110,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: AppRadius.cardAll,
                border: Border.all(
                  color: selected
                      ? context.palette.brandDeep
                      : context.palette.line,
                  width: selected ? 2.5 : 1,
                ),
              ),
              child: Image.asset(photo, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  /// Takes a picture off the phone, sends it to our own server and keeps the
  /// path it answers with. The bytes go as base64 in the same JSON API as
  /// everything else — see `server/src/routes/uploads.js` for why.
  Future<void> _pickPhoto() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      final Uint8List bytes = await file.readAsBytes();
      final String path = await LocalEyesApi().uploadPhoto(
        base64Data: base64Encode(bytes),
        contentType: _typeOf(file.path),
      );
      if (!mounted) return;
      setState(() {
        _photo = path;
        _uploading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _uploading = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  static String _typeOf(String path) {
    final String name = path.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Widget _guestStepper(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 6, AppSpacing.sm, 6),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        children: <Widget>[
          const Expanded(child: Text('Most travellers at once')),
          IconButton(
            onPressed: _maxGuests <= 1
                ? null
                : () => setState(() => _maxGuests--),
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$_maxGuests',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            onPressed: _maxGuests >= 20
                ? null
                : () => setState(() => _maxGuests++),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  InputDecoration _field(String label, String? hint) => InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: context.palette.surfaceHigh,
    border: const OutlineInputBorder(
      borderRadius: AppRadius.cardAll,
      borderSide: BorderSide.none,
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: AppRadius.cardAll,
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: AppRadius.cardAll,
      borderSide: BorderSide(color: context.palette.brand),
    ),
  );

  /// A placeholder for a brand-new tour: the server replaces it with the real
  /// guide block built from the account.
  static const Guide _emptyGuide = Guide(
    id: '',
    name: '',
    yearsOfExperience: 0,
    languages: <String>[],
    rating: 0,
    tourCount: 0,
    responseTime: '',
    bio: '',
    isVerified: false,
  );
}

/// Shows a tour's category and price the way the editor previews it.
class TourSummaryChips extends StatelessWidget {
  const TourSummaryChips({super.key, required this.tour});

  final Tour tour;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        TagChip(label: tour.category, dense: true),
        TagChip(
          label: '\$${tour.pricePerPerson.toStringAsFixed(0)} per person',
          dense: true,
          tone: ChipTone.outline,
        ),
        TagChip(
          label: '${tour.availableDates.length} dates',
          dense: true,
          tone: ChipTone.outline,
        ),
      ],
    );
  }
}
