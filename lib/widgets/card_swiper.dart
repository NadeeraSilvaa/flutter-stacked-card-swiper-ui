import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/event_model.dart';
import 'event_card.dart';

class CardSwiper extends StatefulWidget {
  final List<EventModel> events;
  final Function(EventModel, SwipeDirection)? onSwipe;
  final Function(int)? onCardChanged;

  const CardSwiper({
    super.key,
    required this.events,
    this.onSwipe,
    this.onCardChanged,
  });

  @override
  State<CardSwiper> createState() => _CardSwiperState();
}

enum SwipeDirection { left, right }

class _CardSwiperState extends State<CardSwiper> with TickerProviderStateMixin {
  late List<EventModel> _cards;
  int _currentIndex = 0;
  
  // Drag state
  Offset _dragOffset = Offset.zero;
  double _dragRotation = 0.0;
  bool _isDragging = false;
  
  // Animation controllers
  late AnimationController _swipeController;
  late AnimationController _returnController;
  late AnimationController _stackAnimationController;
  
  // Animations
  late Animation<Offset> _swipeAnimation;
  late Animation<Offset> _returnAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _stackTransition;
  
  // Swipe threshold
  final double _swipeThreshold = 100.0;
  final double _maxRotation = 0.3; // radians

  /// How many cards to render in the deck (stronger depth = more visible stack).
  static const int _maxStackVisible = 5;

  static const double _kScaleStep = 0.048;
  static const double _kYOffsetStep = 20.0;
  static const double _kOpacityStep = 0.065;
  
  @override
  void initState() {
    super.initState();
    _cards = List.from(widget.events);
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    
    _returnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _stackAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    
    _returnAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _returnController,
      curve: Curves.elasticOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _returnController,
      curve: Curves.elasticOut,
    ));
    
    _stackTransition = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _stackAnimationController,
      curve: Curves.easeOutCubic,
    ));
    
    _returnController.addListener(() {
      setState(() {
        _dragOffset = _returnAnimation.value;
        _dragRotation = _rotationAnimation.value;
      });
    });
    
    _stackAnimationController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _returnController.dispose();
    _stackAnimationController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_swipeController.isAnimating || _returnController.isAnimating) return;
    setState(() {
      _isDragging = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    setState(() {
      _dragOffset += details.delta;
      _dragRotation = (_dragOffset.dx / 300) * _maxRotation;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    
    final velocity = details.velocity.pixelsPerSecond.dx;
    final shouldSwipe = _dragOffset.dx.abs() > _swipeThreshold || velocity.abs() > 800;
    
    if (shouldSwipe) {
      final direction = _dragOffset.dx > 0 ? SwipeDirection.right : SwipeDirection.left;
      _animateSwipeOut(direction);
    } else {
      _animateReturn();
    }
  }

  void _animateSwipeOut(SwipeDirection direction) {
    final screenWidth = MediaQuery.of(context).size.width;
    final targetX = direction == SwipeDirection.right ? screenWidth * 1.5 : -screenWidth * 1.5;
    final targetRotation = direction == SwipeDirection.right ? _maxRotation * 1.5 : -_maxRotation * 1.5;
    
    _swipeAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(targetX, _dragOffset.dy + 50),
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));
    
    final rotationTween = Tween<double>(
      begin: _dragRotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));
    
    void swipeListener() {
      setState(() {
        _dragOffset = _swipeAnimation.value;
        _dragRotation = rotationTween.value;
      });
    }

    _swipeController.addListener(swipeListener);
    _swipeController.forward(from: 0).then((_) {
      _swipeController.removeListener(swipeListener);
      if (_currentIndex < _cards.length - 1) {
        widget.onSwipe?.call(_cards[_currentIndex], direction);
        setState(() {
          _currentIndex++;
          _dragOffset = Offset.zero;
          _dragRotation = 0;
        });
        widget.onCardChanged?.call(_currentIndex);
        _stackAnimationController.forward(from: 0);
      } else {
        // Reset to first card when all cards are swiped
        widget.onSwipe?.call(_cards[_currentIndex], direction);
        setState(() {
          _currentIndex = 0;
          _dragOffset = Offset.zero;
          _dragRotation = 0;
        });
        widget.onCardChanged?.call(_currentIndex);
      }
      _swipeController.reset();
    });
  }

  void _animateReturn() {
    _returnAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _returnController,
      curve: Curves.elasticOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: _dragRotation,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _returnController,
      curve: Curves.elasticOut,
    ));
    
    _returnController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return const Center(
        child: Text(
          'No more events',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: _buildCardStack(),
    );
  }

  List<Widget> _buildCardStack() {
    final List<Widget> cardWidgets = [];
    final visibleCards = math.min(_maxStackVisible, _cards.length - _currentIndex);
    
    // Build cards from back to front
    for (int i = visibleCards - 1; i >= 0; i--) {
      final cardIndex = _currentIndex + i;
      if (cardIndex >= _cards.length) continue;
      
      final isTopCard = i == 0;
      cardWidgets.add(_buildCard(i, _cards[cardIndex], isTopCard));
    }
    
    return cardWidgets;
  }

  Widget _buildCard(int stackIndex, EventModel event, bool isTopCard) {
    // Calculate properties based on stack position (deeper stack reads more clearly)
    double scale = 1.0 - (stackIndex * _kScaleStep);
    double verticalOffset = stackIndex * _kYOffsetStep;
    double opacity = 1.0 - (stackIndex * _kOpacityStep);
    
    // Apply stack transition animation for cards moving forward
    if (!isTopCard && _stackAnimationController.isAnimating) {
      final transitionProgress = _stackTransition.value;
      final previousScale = 1.0 - ((stackIndex + 1) * _kScaleStep);
      final previousOffset = (stackIndex + 1) * _kYOffsetStep;
      final previousOpacity = 1.0 - ((stackIndex + 1) * _kOpacityStep);
      
      scale = previousScale + (scale - previousScale) * transitionProgress;
      verticalOffset = previousOffset + (verticalOffset - previousOffset) * transitionProgress;
      opacity = previousOpacity + (opacity - previousOpacity) * transitionProgress;
    }
    
    // Apply drag offset and rotation only to top card
    Offset offset = Offset(0, verticalOffset);
    double rotation = 0.0;
    
    if (isTopCard) {
      offset = Offset(_dragOffset.dx, verticalOffset + _dragOffset.dy);
      rotation = _dragRotation;
      
      // Slight parallax effect on back cards based on drag
      if (_isDragging || _swipeController.isAnimating) {
        // Back cards get slight scale boost as front card moves away
        final dragProgress = (_dragOffset.dx.abs() / 200).clamp(0.0, 1.0);
        for (int j = 1; j < _maxStackVisible; j++) {
          if (stackIndex == j) {
            scale += dragProgress * 0.035;
            verticalOffset -= dragProgress * 12;
          }
        }
      }
    }
    
    Widget card = EventCard(event: event, isInteractive: isTopCard);
    
    // Wrap with gesture detector only for top card
    if (isTopCard) {
      card = GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: card,
      );
    }
    
    return AnimatedPositioned(
      duration: Duration.zero,
      child: Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: rotation,
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}
