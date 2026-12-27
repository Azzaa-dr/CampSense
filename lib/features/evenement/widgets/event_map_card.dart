import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../models/evenement.dart';
import '../services/weather_service.dart';

/// Widget de carte géographique permettant de situer l'événement et de l'ouvrir dans Maps.
class EventMapCard extends StatefulWidget {
  final Evenement evenement;

  const EventMapCard({super.key, required this.evenement});

  @override
  State<EventMapCard> createState() => _EventMapCardState();
}

class _EventMapCardState extends State<EventMapCard> {
  late Future<EventWeather?> _futureGeo;

  @override
  void initState() {
    super.initState();
    _loadGeo();
  }

  void _loadGeo() {
    setState(() {
      _futureGeo = WeatherService.getWeatherForEvent(
        widget.evenement.lieu,
        widget.evenement.dateDebut,
      );
    });
  }

  Future<void> _openGoogleMaps(double lat, double lng, String label) async {
    final googleMapsUrl = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      final geoUrl = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(label)})');
      if (await canLaunchUrl(geoUrl)) {
        await launchUrl(geoUrl);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CsCard(
      padding: const EdgeInsets.all(18),
      child: FutureBuilder<EventWeather?>(
        future: _futureGeo,
        builder: (context, snapshot) {
          final weather = snapshot.data;
          final lat = weather?.latitude;
          final lng = weather?.longitude;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.colors.tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.map_rounded,
                      size: 22,
                      color: context.colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Localisation GPS',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.evenement.lieu,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: context.colors.title,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Visual Pin Box / Coordinates
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.colors.tile,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.colors.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      color: context.colors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.evenement.campsiteName ?? widget.evenement.nom,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lat != null && lng != null
                                ? 'Coordonnées : ${lat.toStringAsFixed(4)}°, ${lng.toStringAsFixed(4)}°'
                                : 'Emplacement du bivouac',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Button to launch Maps
              CsButtonSecondary(
                label: 'Ouvrir la carte Google Maps',
                onPressed: () {
                  if (lat != null && lng != null) {
                    _openGoogleMaps(lat, lng, widget.evenement.lieu);
                  } else {
                    final searchQuery = Uri.parse(
                        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(widget.evenement.lieu)}');
                    launchUrl(searchQuery, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
