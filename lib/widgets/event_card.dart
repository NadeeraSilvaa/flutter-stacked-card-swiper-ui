import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/event_model.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final bool isInteractive;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    this.isInteractive = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
            spreadRadius: -5,
          ),
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            _CardImage(imageUrl: event.imageUrl),
            // Gradient overlay
            _GradientOverlay(),
            // Content
            _CardContent(event: event, onTap: onTap),
          ],
        ),
      ),
    );
  }
}

class _CardImage extends StatelessWidget {
  final String imageUrl;

  const _CardImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: const Color(0xFF1A1A2E),
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              color: const Color(0xFF6366F1),
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFF1A1A2E),
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white24,
              size: 48,
            ),
          ),
        );
      },
    );
  }
}

class _GradientOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.85),
            Colors.black.withOpacity(0.95),
          ],
          stops: const [0.0, 0.3, 0.5, 0.75, 1.0],
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;

  const _CardContent({required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section with category tag
          _CategoryTag(category: event.category),
          const Spacer(),
          // Bottom content
          _BottomContent(event: event, onTap: onTap),
        ],
      ),
    );
  }
}

class _CategoryTag extends StatelessWidget {
  final String category;

  const _CategoryTag({required this.category});

  Color _getCategoryColor() {
    switch (category.toUpperCase()) {
      case 'MUSIC':
        return const Color(0xFF8B5CF6);
      case 'NIGHTLIFE':
        return const Color(0xFFEC4899);
      case 'SPORTS':
        return const Color(0xFF10B981);
      case 'FOOD & DRINK':
        return const Color(0xFFF59E0B);
      case 'ARTS':
        return const Color(0xFF06B6D4);
      case 'NETWORKING':
        return const Color(0xFF6366F1);
      case 'WELLNESS':
        return const Color(0xFF14B8A6);
      case 'CINEMA':
        return const Color(0xFFA855F7);
      case 'SOCIAL':
        return const Color(0xFFF472B6);
      case 'FITNESS':
        return const Color(0xFF22C55E);
      case 'COMEDY':
        return const Color(0xFFFBBF24);
      default:
        return const Color(0xFF6366F1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor();
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Text(
            category,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomContent extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;

  const _BottomContent({required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text(
          event.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        // Date and time row
        Row(
          children: [
            _InfoChip(
              icon: Icons.calendar_today_rounded,
              text: event.date,
            ),
            const SizedBox(width: 16),
            _InfoChip(
              icon: Icons.access_time_rounded,
              text: event.time,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Location row
        _InfoChip(
          icon: Icons.location_on_rounded,
          text: event.location,
          iconColor: const Color(0xFFEC4899),
        ),
        const SizedBox(height: 16),
        // Description
        Text(
          event.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        // Bottom row with attendees and action button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Attendees
            _AttendeesInfo(count: event.attendees),
            // Action button
            _ActionButton(onTap: onTap),
          ],
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;

  const _InfoChip({
    required this.icon,
    required this.text,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: iconColor ?? Colors.white.withOpacity(0.6),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AttendeesInfo extends StatelessWidget {
  final int count;

  const _AttendeesInfo({required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Stacked avatars
        SizedBox(
          width: 68,
          height: 28,
          child: Stack(
            children: List.generate(3, (index) {
              return Positioned(
                left: index * 20.0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1A1A2E),
                      width: 2,
                    ),
                    gradient: LinearGradient(
                      colors: [
                        [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                        [const Color(0xFFEC4899), const Color(0xFFF472B6)],
                        [const Color(0xFF06B6D4), const Color(0xFF22D3EE)],
                      ][index],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      ['A', 'B', 'C'][index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '+$count going',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _ActionButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6366F1),
              Color(0xFF8B5CF6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_forward_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
