import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/station.dart';

/// Liste des stations avec les nouveaux champs (id et isAvailable)
final List<Station> defaultStations = [
  const Station(
    id: "1",
    name: "Station Total - Kaloum",
    lat: 9.5125,
    lng: -13.7125,
    fuel: "Essence, Diesel",
    hours: "24/7",
    brand: "Total",
    isAvailable: true, // Par défaut
  ),
  const Station(
    id: "2",
    name: "Shell Express - Dixinn",
    lat: 9.5380,
    lng: -13.6940,
    fuel: "Essence, Diesel, GPL",
    hours: "06:00 - 22:00",
    brand: "Shell",
    isAvailable: true,
  ),
  const Station(
    id: "3",
    name: "Oilibya - Hamdallaye",
    lat: 9.5372,
    lng: -13.6558,
    fuel: "Essence, Diesel, GPL",
    hours: "24/7",
    brand: "Oilibya",
    isAvailable: false, // Exemple de rupture
  ),
  const Station(
    id: "4",
    name: "Total Matoto",
    lat: 9.5691,
    lng: -13.6765,
    fuel: "Essence, Diesel",
    hours: "06:00 - 22:00",
    brand: "Total",
    isAvailable: true,
  ),
  const Station(
    id: "5",
    name: "Texaco - Bambeto",
    lat: 9.5580,
    lng: -13.6420,
    fuel: "Essence, Diesel",
    hours: "24/7",
    brand: "Texaco",
    isAvailable: true,
  ),
  const Station(
    id: "6",
    name: "Shell Ratoma",
    lat: 9.5650,
    lng: -13.6350,
    fuel: "Essence, Diesel, GPL",
    hours: "06:00 - 23:00",
    brand: "Shell",
    isAvailable: true,
  ),
  const Station(
    id: "7",
    name: "Oilibya Kipé",
    lat: 9.5700,
    lng: -13.6280,
    fuel: "Essence, Diesel",
    hours: "24/7",
    brand: "Oilibya",
    isAvailable: true,
  ),
  const Station(
    id: "8",
    name: "SONAP Tombo",
    lat: 9.5000,
    lng: -13.7200,
    fuel: "Essence, Diesel",
    hours: "07:00 - 20:00",
    brand: "SONAP",
    isAvailable: false,
  ),
  const Station(
    id: "9",
    name: "Total Coléah",
    lat: 9.5250,
    lng: -13.6800,
    fuel: "Essence, Diesel, GPL",
    hours: "24/7",
    brand: "Total",
    isAvailable: true,
  ),
  const Station(
    id: "10",
    name: "Shell Autoroute",
    lat: 9.5800,
    lng: -13.6150,
    fuel: "Essence, Diesel",
    hours: "24/7",
    brand: "Shell",
    isAvailable: true,
  ),
];

/// CORRECTION : On utilise StreamProvider pour que HomeScreen.when() fonctionne
/// Même si c'est statique, cela permet d'éviter le rouge dans le HomeScreen.
final stationsProvider = StreamProvider<List<Station>>((ref) {
  // On renvoie la liste comme un flux (Stream)
  return Stream.value(defaultStations);
});
