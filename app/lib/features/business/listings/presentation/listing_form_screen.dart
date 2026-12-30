import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/listings/application/listing_form_provider.dart';
import 'package:save_it/features/business/listings/data/listing_photo_source.dart';
import 'package:save_it/features/business/listings/data/supabase_listings_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_form.dart';
import 'package:save_it/features/business/listings/domain/listing_form_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_photo.dart';
import 'package:save_it/features/business/listings/presentation/category_artwork.dart';
import 'package:save_it/features/business/listings/presentation/remove_listing_dialog.dart';
import 'package:save_it/l10n/context_l10n.dart';

class ListingFormScreen extends ConsumerWidget {
  const ListingFormScreen({this.listingId, super.key});

  final String? listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ref.watch(listingFormSeedProvider(listingId));
    final l10n = context.l10n;
    return Scaffold(
      key: const Key('listing-form'),
      appBar: AppBar(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.onPrimary,
        title: Text(
          listingId == null ? l10n.listingNewTitle : l10n.listingEditTitle,
        ),
      ),
      body: seed.when(
        loading: () => const SaveItLoadingState(),
        error: (error, stack) => Center(
          child: SaveItErrorState(
            title: l10n.galleryErrorTitle,
            message: l10n.listingFormError,
            onRetry: () => ref.invalidate(listingFormSeedProvider(listingId)),
          ),
        ),
        data: (value) => _ListingForm(seed: value),
      ),
    );
  }
}

class _ListingForm extends ConsumerStatefulWidget {
  const _ListingForm({required this.seed});

  final ListingFormSeed seed;

  @override
  ConsumerState<_ListingForm> createState() => _ListingFormState();
}

class _ListingFormState extends ConsumerState<_ListingForm> {
  late final TextEditingController _name;
  late final TextEditingController _original;
  late final TextEditingController _discounted;
  late int? _categoryId;
  late final Set<int> _tags;
  late int _quantity;
  Uint8List? _photo;
  var _saving = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final listing = widget.seed.listing;
    _name = TextEditingController(text: listing?.name ?? '');
    _original = TextEditingController(
      text: listing == null ? '' : _plain(listing.originalFils),
    );
    _discounted = TextEditingController(
      text: listing == null ? '' : _plain(listing.discountedFils),
    );
    _categoryId =
        listing?.categoryId ??
        (widget.seed.categories.isEmpty
            ? null
            : widget.seed.categories.first.id);
    _tags = {...?listing?.tagIds};
    _quantity = listing?.quantity ?? 1;
  }

  @override
  void dispose() {
    _name.dispose();
    _original.dispose();
    _discounted.dispose();
    super.dispose();
  }

  ListingPrices get _prices => ListingPrices(
    originalFils: parseAedFils(_original.text),
    discountedFils: parseAedFils(_discounted.text),
    quantity: _quantity,
    reserved: widget.seed.listing?.reserved ?? 0,
    minDiscount: widget.seed.minDiscount,
  );

  Future<void> _pick({required bool fromCamera}) async {
    final source = ref.read(listingPhotoSourceProvider);
    final bytes = fromCamera
        ? await source.takePhoto()
        : await source.chooseFromGallery();
    if (bytes == null || !mounted) {
      return;
    }
    setState(() => _photo = compressListingPhoto(bytes));
  }

  Future<void> _save() async {
    final prices = _prices;
    final categoryId = _categoryId;
    if (!prices.canSave || categoryId == null || _name.text.trim().isEmpty) {
      return;
    }
    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await ref.read(publishListingProvider)(
        ListingSave(
          name: _name.text,
          categoryId: categoryId,
          tagIds: _tags.toList(),
          originalFils: prices.originalFils!,
          discountedFils: prices.discountedFils!,
          quantity: _quantity,
          listingId: widget.seed.listing?.id,
          photo: _photo,
        ),
      );

      if (mounted) {
        context.pop(true);
      }
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _formError = messageForCode(
            context.l10n,
            error.code,
            detail: error.detail,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prices = _prices;
    final reserved = widget.seed.listing?.reserved ?? 0;
    final canSave =
        prices.canSave && _categoryId != null && _name.text.trim().isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(l10n.listingPhotoOptional, style: AppType.label),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            CategoryArtwork(categoryId: _categoryId, bytes: _photo),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: SaveItButton(
                label: l10n.actionTakePhoto,
                variant: SaveItButtonVariant.secondary,
                onPressed: () => _pick(fromCamera: true),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: SaveItButton(
                label: l10n.actionGallery,
                variant: SaveItButtonVariant.secondary,
                onPressed: () => _pick(fromCamera: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _name,
          decoration: InputDecoration(labelText: l10n.fieldListingName),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<int>(
          initialValue: _categoryId,
          decoration: InputDecoration(labelText: l10n.fieldCategory),
          items: [
            for (final category in widget.seed.categories)
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: (value) => setState(() => _categoryId = value),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.fieldDietaryTags, style: AppType.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final tag in widget.seed.tags)
              FilterChip(
                label: Text(tag.name),
                selected: _tags.contains(tag.id),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _tags.add(tag.id);
                  } else {
                    _tags.remove(tag.id);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('original-price'),
                controller: _original,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(labelText: l10n.fieldOriginalPrice),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                key: const Key('discounted-price'),
                controller: _discounted,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.fieldDiscountedPrice,
                  errorText: prices.discountTooSmall ? ' ' : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (prices.percentOff != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(
                  l10n.percentOff(prices.percentOff!),
                  key: const Key('discount-badge'),
                  style: AppType.label.copyWith(
                    color: prices.discountTooSmall
                        ? AppColors.error
                        : AppColors.accentText,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (prices.discountTooSmall && prices.maxDiscountedFils != null)
          Text(
            l10n.discountTooSmall(_percent(widget.seed.minDiscount)),
            key: const Key('discount-error'),
            style: AppType.caption.copyWith(color: AppColors.error),
          ),
        if (prices.discountTooSmall && prices.maxDiscountedFils != null)
          Text(
            l10n.discountMaxPrice(
              formatFils(prices.originalFils!),
              formatFils(prices.maxDiscountedFils!),
            ),
            style: AppType.caption,
          ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.fieldQuantity, style: AppType.label),
                  if (reserved > 0)
                    Text(
                      l10n.alreadyReserved(reserved),
                      style: AppType.caption,
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: _quantity > 1
                  ? () => setState(() => _quantity -= 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Text('$_quantity', key: const Key('listing-quantity')),
            IconButton(
              onPressed: () => setState(() => _quantity += 1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        if (prices.quantityTooLow) ...[
          Text(
            l10n.quantityTooLow(reserved),
            key: const Key('quantity-error'),
            style: AppType.caption.copyWith(color: AppColors.error),
          ),
          Text(l10n.quantityTooLowHint(reserved), style: AppType.caption),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (widget.seed.listing != null)
          SaveItButton(
            label: l10n.actionRemoveListing,
            variant: SaveItButtonVariant.text,
            onPressed: _saving
                ? null
                : () async {
                    final listing = widget.seed.listing!;
                    final confirmed = await confirmRemoveListing(
                      context,
                      name: listing.name,
                      reserved: listing.reserved,
                    );
                    if (!confirmed || !context.mounted) {
                      return;
                    }
                    await ref
                        .read(listingsRepositoryProvider)
                        .remove(listing.id);
                    if (context.mounted) {
                      context.pop(true);
                    }
                  },
          ),
        if (_formError != null)
          Text(
            _formError!,
            style: AppType.caption.copyWith(color: AppColors.error),
          ),
        SaveItButton(
          label: l10n.actionPublish,
          isLoading: _saving,
          onPressed: canSave && !_saving ? _save : null,
        ),
      ],
    );
  }
}

String _plain(int fils) {
  final dirhams = fils / 100;
  return dirhams.toStringAsFixed(dirhams.truncateToDouble() == dirhams ? 0 : 2);
}

int _percent(double discount) => (discount * 100).round();
