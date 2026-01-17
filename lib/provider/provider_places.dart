import 'dart:io';

import 'package:favorite_places/model/place.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path; // to get the file name
import 'package:path_provider/path_provider.dart'
    as syspaths; // to get the app dir
import 'package:sqflite/sqflite.dart' as sql;

Future<sql.Database> _getDatabase() async {
  final dbPath = await sql.getDatabasesPath();
  final db = await sql.openDatabase(
    path.join(dbPath, 'places.db'),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE places(id TEXT PRIMARY KEY, title TEXT, image TEXT, lat REAL, lng REAL, address TEXT)',
      );
    },
    version: 1,
  );
  return db;
}

class PlacesNotifier extends Notifier<List<Place>> {
  //the notifier dont use a constructor Because Notifier does NOT accept constructors with state.
  // PlacesNotifier() : super(const []); // default value

  @override
  List<Place> build() => [];

  //add by place
  // void addPlace(Place place) {
  //   state = [...state, place];
  // }

  Future<void> loadPlaces() async {
    final db = await _getDatabase();
    final data = await db.query('places');
    final Places = data
        .map(
          (row) => Place(
            id: row['id'] as String,
            title: row['title'] as String,
            image: File(row['image'] as String),
            location: PlaceLocation(
              latitude: row['lat'] as double,
              longitude: row['lng'] as double,
              address: row['address'] as String,
            ),
          ),
        )
        .toList();
    state = Places;
  }

  void addPlace(String title, File image, PlaceLocation location) async {
    final appDir = await syspaths.getApplicationSupportDirectory();
    final fileName = path.basename(image.path); // get the file name
    final copedImage = await image.copy(
      '${appDir.path}/$fileName',
    ); // copy the file and return the new file path
    final newPlace = Place(title: title, image: copedImage, location: location);
    final db = await _getDatabase();
    db.insert('places', {
      'id': newPlace.id,
      'title': newPlace.title,
      'image': newPlace.image.path,
      'lat': newPlace.location.latitude,
      'lng': newPlace.location.longitude,
      'address': newPlace.location.address,
    });
    state = [newPlace, ...state];
  }
}

final placesProvider = NotifierProvider<PlacesNotifier, List<Place>>(
  () => PlacesNotifier(),
);
