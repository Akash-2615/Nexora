// event_detail_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  EventModel? _event;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvent();
  }

  Future<void> _loadEvent() async {
    final event = await context.read<EventProvider>().getEvent(widget.eventId);
    if (mounted) setState(() { _event = event; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthProvider>().uid ?? '';
    final event = _event;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.violet))
          : event == null
              ? const Center(child: Text('Event not found', style: TextStyle(color: AppColors.textSecond)))
              : CustomScrollView(
                  slivers: [
                    // Hero image
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      backgroundColor: AppColors.bgPrimary,
                      leading: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        background: event.imageUrl.isNotEmpty
                            ? Image.network(event.imageUrl, fit: BoxFit.cover)
                            : Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Icon(Icons.event_rounded,
                                    color: Colors.white30, size: 80),
                              ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Category + status
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.violet.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(event.category,
                                    style: const TextStyle(
                                        color: AppColors.violetLight,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 8),
                              if (event.isFree)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text('FREE',
                                      style: TextStyle(
                                          color: AppColors.success,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          Text(event.title,
                              style: Theme.of(context).textTheme.displayMedium),

                          const SizedBox(height: 16),

                          // Date
                          _InfoRow(
                            icon: Icons.calendar_today_rounded,
                            color: AppColors.amber,
                            text: DateFormat('EEE, MMM d • h:mm a').format(event.startTime),
                          ),
                          const SizedBox(height: 10),

                          // Location
                          _InfoRow(
                            icon: Icons.location_on_rounded,
                            color: AppColors.pink,
                            text: event.location,
                          ),
                          const SizedBox(height: 10),

                          // Host
                          _InfoRow(
                            icon: Icons.person_rounded,
                            color: AppColors.cyan,
                            text: 'Hosted by ${event.hostName}',
                          ),
                          const SizedBox(height: 10),

                          // Attendees
                          _InfoRow(
                            icon: Icons.people_rounded,
                            color: AppColors.violet,
                            text: '${event.attendeeCount} attending'
                                '${event.maxAttendees > 0 ? ' / ${event.maxAttendees} max' : ''}',
                          ),

                          const SizedBox(height: 24),

                          // Description
                          Text('About this event',
                              style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 10),
                          Text(event.description,
                              style: const TextStyle(
                                  color: AppColors.textSecond,
                                  height: 1.6,
                                  fontSize: 15)),

                          if (event.tags.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 8,
                              children: event.tags
                                  .map((t) => Chip(
                                        label: Text('#$t',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecond)),
                                        backgroundColor: AppColors.surface,
                                      ))
                                  .toList(),
                            ),
                          ],

                          const SizedBox(height: 32),

                          // RSVP buttons
                          Row(
                            children: [
                              Expanded(
                                child: NexButton(
                                  label: event.isAttending(uid)
                                      ? 'Cancel RSVP'
                                      : 'RSVP Now',
                                  onPressed: () async {
                                    await context.read<EventProvider>().rsvpEvent(event.id, uid);
                                    _loadEvent();
                                  },
                                  gradient: event.isAttending(uid)
                                      ? null
                                      : AppColors.violetGrad,
                                  outlined: event.isAttending(uid),
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () async {
                                  await context.read<EventProvider>().markInterested(event.id, uid);
                                  _loadEvent();
                                },
                                child: Container(
                                  width: 50, height: 50,
                                  decoration: BoxDecoration(
                                    color: event.isInterested(uid)
                                        ? AppColors.amber.withOpacity(0.2)
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.divider),
                                  ),
                                  child: Icon(
                                    event.isInterested(uid)
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: AppColors.amber,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 40),
                        ]),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InfoRow({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: AppColors.textSecond, fontSize: 14)),
        ),
      ],
    );
  }
}


