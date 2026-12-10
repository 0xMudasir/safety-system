import 'package:safetysystem/core/geo/geo_point.dart';

// GPS readings 15 s apart (A5.6) while driving north at about 40 km/h along
// the first stretch of `testRoutePath`, with the few metres of noise of a
// phone's GPS. The distances in the comments were worked out on the sphere,
// independently of the app's code.

/// Every reading within 5 m of the route.
const onRouteTrace = [
  GeoPoint(33.684412, 73.047931), // 2.9 m off, 1.3 m along
  GeoPoint(33.685920, 73.047862), // 3.5 m off, 169.0 m along
  GeoPoint(33.687410, 73.047948), // 4.4 m off, 334.7 m along
  GeoPoint(33.688905, 73.047874), // 2.4 m off, 500.9 m along
  GeoPoint(33.690398, 73.047920), // 1.9 m off, 666.9 m along
  GeoPoint(33.691890, 73.047885), // 1.4 m off, 832.9 m along
  GeoPoint(33.693402, 73.047950), // 4.6 m off, 1001.0 m along
  GeoPoint(33.694897, 73.047861), // 3.6 m off, 1167.2 m along
];

/// On the route, then a turn east onto a road 250 m away, kept for four
/// readings: the 6th to 9th readings are beyond 100 m.
const offRouteTrace = [
  GeoPoint(33.684412, 73.047931), // 2.9 m off
  GeoPoint(33.685920, 73.047862), // 3.5 m off
  GeoPoint(33.687410, 73.047948), // 4.4 m off
  GeoPoint(33.688905, 73.047874), // 2.4 m off
  GeoPoint(33.690120, 73.048900), // 92.5 m off, turning
  GeoPoint(33.690350, 73.050600), // 249.8 m off
  GeoPoint(33.691850, 73.050620), // 251.6 m off
  GeoPoint(33.693340, 73.050580), // 247.9 m off
  GeoPoint(33.694850, 73.050640), // 253.5 m off
];

/// On the route, with one reading that jumps 398 m away, as GPS can.
const gpsJumpTrace = [
  GeoPoint(33.684412, 73.047931), // 2.9 m off
  GeoPoint(33.685920, 73.047862), // 3.5 m off
  GeoPoint(33.687410, 73.052200), // 397.8 m off
  GeoPoint(33.688905, 73.047874), // 2.4 m off
  GeoPoint(33.690398, 73.047920), // 1.9 m off
];
