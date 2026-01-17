import 'dart:io';

import 'package:favorite_places/model/place.dart';
import 'package:favorite_places/provider/provider_places.dart';
import 'package:favorite_places/widgets/image_input.dart';
import 'package:favorite_places/widgets/location_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddPlace extends ConsumerStatefulWidget {
  const AddPlace({super.key});

  @override
  ConsumerState<AddPlace> createState() => _AddPlaceState();
}

class _AddPlaceState extends ConsumerState<AddPlace> {
  // String _placeTitle = '';

  // late final place = PlacesList.add(Place(title: _placeTitle));

  @override
  Widget build(BuildContext context) {
    final _textcontroller = TextEditingController();
    File? _pickedImage;
    PlaceLocation? _pickedLocation; //? to make it nullable
    void _savePlace() {
      final enteredTitle = _textcontroller.text;
      if (enteredTitle.isEmpty ||
          _pickedImage == null ||
          _pickedLocation == null) {
        return;
      }
      ref
          .read(placesProvider.notifier)
          .addPlace(enteredTitle, _pickedImage!, _pickedLocation!);
      Navigator.of(context).pop();
    }

    @override
    dispose() {
      _textcontroller.dispose();
      super.dispose();
    }

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: _textcontroller,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onBackground,
                ),
                decoration: InputDecoration(labelText: 'Title'),
              ),
              SizedBox(height: 16),
              ImageInput(
                onPickImage: (image) {
                  _pickedImage = image;
                },
              ),
              SizedBox(height: 16),
              LocationInput(
                onSelectLocation: (location) => _pickedLocation = location,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigator.pop(context, places);
                  _savePlace();
                  dispose();
                },
                icon: const Icon(Icons.add),
                label: Text(' Add Place'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
