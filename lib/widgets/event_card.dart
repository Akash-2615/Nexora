import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/event_model.dart';
import '../providers/event_provider.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final String currentUid;

  const EventCard({super.key, required this.event, required this.currentUid});

  @override
  Widget build(BuildContext context) {
    final isAttending = event.isAttending(currentUid);
    final isInterested = event.isInterested(currentUid);

    return GestureDetector(
      onTap: () => context.go('/home/event/${event.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: event.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: event.imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _gradientForCategory(event.category),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20, top: -20,
                            child: Container(
                              width: 120, height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.08),
                              ),
                            ),
                          ),
                          Center(
                            child: Icon(
                              _iconForCategory(event.category),
                              color: Colors.white.withOpacity(0.8),
                              size: 48,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + free badge
                  Row(
                    children: [
                      _Badge(
                        label: event.category,
                        color: AppColors.violet,
                      ),
                      const SizedBox(width: 6),
                      if (event.isFree)
                        _Badge(label: 'FREE', color: AppColors.success),
                      const Spacer(),
                      // Interest button
                      GestureDetector(
                        onTap: () => context
                            .read<EventProvider>()
                            .markInterested(event.id, currentUid),
                        child: Icon(
                          isInterested
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: AppColors.amber,
                          size: 22,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    event.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppColors.amber, size: 14),
                      const SizedBox(width: 5),
                      Text(
                        DateFormat('EEE, MMM d • h:mm a')
                            .format(event.startTime),
                        style: const TextStyle(
                            color: AppColors.textSecond,
                            fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.pink, size: 14),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppColors.textSecond,
                              fontSize: 12),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      // Avatars
                      SizedBox(
                        height: 26,
                        child: Stack(
                          children: List.generate(
                            event.attendeeCount > 3
                                ? 3
                                : event.attendeeCount,
                            (i) => Positioned(
                              left: i * 18.0,
                              child: CircleAvatar(
                                radius: 13,
                                backgroundColor: [
                                  AppColors.violet,
                                  AppColors.pink,
                                  AppColors.cyan,
                                ][i % 3],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${event.attendeeCount} attending',
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12),
                      ),
                      const Spacer(),
                      // RSVP button
                      GestureDetector(
                        onTap: () => context
                            .read<EventProvider>()
                            .rsvpEvent(event.id, currentUid),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            gradient:
                                isAttending ? null : AppColors.violetGrad,
                            color: isAttending
                                ? AppColors.surface
                                : null,
                            borderRadius: BorderRadius.circular(10),
                            border: isAttending
                                ? Border.all(
                                    color: AppColors.divider)
                                : null,
                          ),
                          child: Text(
                            isAttending ? 'Going ✓' : 'RSVP',
                            style: TextStyle(
                              color: isAttending
                                  ? AppColors.textMuted
                                  : Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _gradientForCategory(String cat) {
    switch (cat) {
      case 'Music':       return [const Color(0xFF7C3AED), const Color(0xFFEC4899)];
      case 'Sports':      return [const Color(0xFF059669), const Color(0xFF0EA5E9)];
      case 'Food':        return [const Color(0xFFF59E0B), const Color(0xFFEF4444)];
      case 'Art':         return [const Color(0xFFEC4899), const Color(0xFF8B5CF6)];
      case 'Technology':  return [const Color(0xFF0EA5E9), const Color(0xFF7C3AED)];
      case 'Networking':  return [const Color(0xFF0284C7), const Color(0xFF0D9488)];
      default:            return [const Color(0xFF7C3AED), const Color(0xFF5B21B6)];
    }
  }

  IconData _iconForCategory(String cat) {
    switch (cat) {
      case 'Music':        return Icons.music_note_rounded;
      case 'Sports':       return Icons.sports_soccer_rounded;
      case 'Food':         return Icons.restaurant_rounded;
      case 'Art':          return Icons.palette_rounded;
      case 'Technology':   return Icons.computer_rounded;
      case 'Workshop':     return Icons.build_rounded;
      case 'Volunteering': return Icons.volunteer_activism_rounded;
      default:             return Icons.event_rounded;
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700),
      ),
    );
  }
}
