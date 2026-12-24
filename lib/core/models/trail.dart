class Trail {
  final String name;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final int elevationGainM;
  final Duration duration;
  final String difficulty;
  final String description;
  final List<TrailStop> stops;

  const Trail({
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.elevationGainM,
    required this.duration,
    required this.difficulty,
    required this.description,
    required this.stops,
  });

  static const sample = Trail(
    name: 'Sendero Laguna Azul',
    location: 'Parque Natural Sierra Alta',
    imageUrl:
        'https://images.unsplash.com/photo-1439853949127-fa647821eba0'
        '?w=1600&q=80',
    rating: 4.8,
    reviewCount: 326,
    distanceKm: 12.4,
    elevationGainM: 680,
    duration: Duration(hours: 4, minutes: 30),
    difficulty: 'Moderada',
    description:
        'Una ruta circular que atraviesa un bosque de pinos y asciende hasta '
        'una laguna glaciar rodeada de cumbres. El último tramo es empinado, '
        'pero la vista compensa el esfuerzo. Sal temprano: por la tarde suele '
        'levantarse viento.',
    stops: [
      TrailStop(name: 'Refugio El Pinar', distanceKm: 0),
      TrailStop(name: 'Mirador del Valle', distanceKm: 3.2),
      TrailStop(name: 'Laguna Azul', distanceKm: 6.1),
      TrailStop(name: 'Regreso al refugio', distanceKm: 12.4),
    ],
  );
}

class TrailStop {
  final String name;
  final double distanceKm;

  const TrailStop({required this.name, required this.distanceKm});
}
