import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_card.dart';
import '../models/evenement.dart';
import '../services/weather_service.dart';

/// Widget de carte météo dynamique pour la date et le lieu de l'événement.
class WeatherCard extends StatefulWidget {
  final Evenement evenement;

  const WeatherCard({super.key, required this.evenement});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  late Future<EventWeather?> _future;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  void _loadWeather() {
    setState(() {
      _future = WeatherService.getWeatherForEvent(
        widget.evenement.lieu,
        widget.evenement.dateDebut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<EventWeather?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CsCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 14),
                Text(
                  'Chargement de la météo...',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        final weather = snapshot.data;
        if (weather == null) {
          return CsCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.wb_cloudy_outlined,
                    size: 24, color: context.colors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Météo indisponible pour ${widget.evenement.lieu}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  onPressed: _loadWeather,
                ),
              ],
            ),
          );
        }

        return CsCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête météo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.colors.tile,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          weather.iconData,
                          size: 24,
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Météo du jour',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            weather.description,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: context.colors.title,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Température max/min
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${weather.tempMax.round()}°C',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: context.colors.primary,
                        ),
                      ),
                      Text(
                        'Min: ${weather.tempMin.round()}°C',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Détails vent / précipitations / lieu
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _weatherMetric(
                    context,
                    icon: Icons.air_rounded,
                    label: 'Vent',
                    value: weather.windSpeed != null
                        ? '${weather.windSpeed!.round()} km/h'
                        : '--',
                  ),
                  _weatherMetric(
                    context,
                    icon: Icons.water_drop_outlined,
                    label: 'Pluie',
                    value: weather.precipitation != null
                        ? '${weather.precipitation} mm'
                        : '0 mm',
                  ),
                  _weatherMetric(
                    context,
                    icon: Icons.place_outlined,
                    label: 'Zone',
                    value: weather.locationName,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _weatherMetric(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: context.colors.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: context.colors.textSecondary,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
